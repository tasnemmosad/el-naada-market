
const express = require('express');
const db = require('../config/database');
const authenticateToken = require('../middleware/auth_middleware');

const router = express.Router();

router.use(authenticateToken);

// التأكد أن المستخدم موظف مسجل في قاعدة البيانات
async function requireEmployee(req, res, next) {
  try {
    const userId = req.user?.userId;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'يجب تسجيل الدخول أولاً.',
      });
    }

    const [users] = await db.execute(
      'SELECT id, type FROM users WHERE id = ? LIMIT 1',
      [userId]
    );

    if (users.length === 0 || users[0].type !== 'employee') {
      return res.status(403).json({
        success: false,
        message: 'هذه الصلاحية متاحة للموظفين فقط.',
      });
    }

    next();
  } catch (error) {
    console.error('Employee authorization error:', error);

    return res.status(500).json({
      success: false,
      message: 'حدث خطأ أثناء التحقق من الصلاحيات.',
    });
  }
}

router.use(requireEmployee);

// التحقق من رقم الطلب
function validOrderId(value) {
  const id = Number(value);
  return Number.isSafeInteger(id) && id > 0;
}

// تحويل السعر إلى قروش لتجنب أخطاء الكسور
function toCents(value) {
  return Math.round(Number(value) * 100);
}

// GET /employee/orders
// عرض جميع الطلبات
router.get('/', async (req, res) => {
  try {
    const [orders] = await db.execute(`
      SELECT
        id,
        customer_id,
        delivery_type,
        payment_method,
        delivery_address,
        total,
        status,
        created_at,
        updated_at,
        created_by,
        updated_by
      FROM orders
      ORDER BY created_at DESC, id DESC
    `);

    return res.json({
      success: true,
      count: orders.length,
      orders,
    });
  } catch (error) {
    console.error('Employee get orders error:', error);

    return res.status(500).json({
      success: false,
      message: 'فشل تحميل الطلبات.',
    });
  }
});

// GET /employee/orders/:id
// تفاصيل الطلب
router.get('/:id', async (req, res) => {
  let connection;

  try {
    const orderId = Number(req.params.id);

    if (!validOrderId(orderId)) {
      return res.status(400).json({
        success: false,
        message: 'رقم الطلب غير صحيح.',
      });
    }

    connection = await db.getConnection();

    const [orders] = await connection.execute(
      `SELECT * FROM orders WHERE id = ? LIMIT 1`,
      [orderId]
    );

    if (orders.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'الطلب غير موجود.',
      });
    }

    const [items] = await connection.execute(
      `SELECT
        id,
        product_id,
        price_id,
        product_name,
        unit_price,
        quantity,
        subtotal
       FROM order_items
       WHERE order_id = ?
       ORDER BY id ASC`,
      [orderId]
    );

    return res.json({
      success: true,
      order: {
        ...orders[0],
        items,
      },
    });
  } catch (error) {
    console.error('Employee order details error:', error);

    return res.status(500).json({
      success: false,
      message: 'فشل تحميل تفاصيل الطلب.',
    });
  } finally {
    if (connection) connection.release();
  }
});

// PUT /employee/orders/:id/items
// تعديل المنتجات والكميات داخل الطلب
// items = [{ product_id: 1, quantity: 0.5 }, ...]

router.put('/:id/items', async (req, res) => {
  let connection;
  let transactionStarted = false;

  try {
    const orderId = Number(req.params.id);
    const employeeId = req.user.userId;
    const items = req.body?.items;

    if (!validOrderId(orderId)) {
      return res.status(400).json({
        success: false,
        message: 'رقم الطلب غير صحيح.',
      });
    }

    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'يجب أن يحتوي الطلب على منتج واحد على الأقل.',
      });
    }

    // التحقق من البيانات ومنع تكرار المنتج
    const productIds = new Set();

    for (const item of items) {
      const productId = Number(item.product_id);
      const quantity = Number(item.quantity);

      if (
        !Number.isSafeInteger(productId) ||
        productId <= 0 ||
        !Number.isFinite(quantity) ||
        quantity <= 0 ||
        quantity > 9999.99 ||
        Math.abs(quantity * 100 - Math.round(quantity * 100)) > 0.000001
      ) {
        return res.status(400).json({
          success: false,
          message: 'بيانات المنتجات أو الكميات غير صحيحة.',
        });
      }

      if (productIds.has(productId)) {
        return res.status(400).json({
          success: false,
          message: 'لا يمكن تكرار نفس المنتج داخل الطلب.',
        });
      }

      productIds.add(productId);
    }

    connection = await db.getConnection();

    await connection.beginTransaction();
    transactionStarted = true;

    // قفل الطلب أثناء التعديل
    const [orders] = await connection.execute(
      `SELECT id, status
       FROM orders
       WHERE id = ?
       FOR UPDATE`,
      [orderId]
    );

    if (orders.length === 0) {
      const error = new Error('الطلب غير موجود.');
      error.statusCode = 404;
      throw error;
    }

    if (orders[0].status === 'delivered') {
      const error = new Error(
        'لا يمكن تعديل طلب تم تسليمه.'
      );
      error.statusCode = 409;
      throw error;
    }

    // قراءة المنتجات القديمة
    const [oldItems] = await connection.execute(
      `SELECT *
       FROM order_items
       WHERE order_id = ?
       FOR UPDATE`,
      [orderId]
    );

    const oldItemsMap = new Map();

    for (const item of oldItems) {
      if (item.product_id !== null) {
        oldItemsMap.set(Number(item.product_id), item);
      }
    }

    const finalItems = [];
    let totalInCents = 0;

    for (const requestedItem of items) {
      const productId = Number(requestedItem.product_id);
      const quantity = Number(requestedItem.quantity);
      const quantityHundredths = Math.round(quantity * 100);

      const oldItem = oldItemsMap.get(productId);

      let productName;
      let unitPrice;
      let priceId;

      if (oldItem) {
        // الاحتفاظ بالسعر التاريخي للمنتج الموجود
        productName = oldItem.product_name;
        unitPrice = Number(oldItem.unit_price);
        priceId = oldItem.price_id;
      } else {
        // إضافة منتج جديد بالسعر الحالي
        const [products] = await connection.execute(
          `SELECT id, name_ar, in_stock
           FROM products
           WHERE id = ?
           LIMIT 1
           FOR UPDATE`,
          [productId]
        );

        if (
          products.length === 0 ||
          Number(products[0].in_stock) !== 1
        ) {
          const error = new Error(
            'أحد المنتجات الجديدة غير موجود أو غير متاح.'
          );
          error.statusCode = 409;
          throw error;
        }

        const [prices] = await connection.execute(
          `SELECT id, unit_price
           FROM product_prices
           WHERE product_id = ?
           ORDER BY valid_from DESC, id DESC
           LIMIT 1`,
          [productId]
        );

        if (prices.length === 0) {
          const error = new Error(
            `لا يوجد سعر مسجل للمنتج ${products[0].name_ar}.`
          );
          error.statusCode = 409;
          throw error;
        }

        productName = products[0].name_ar;
        unitPrice = Number(prices[0].unit_price);
        priceId = prices[0].id;
      }

      if (!Number.isFinite(unitPrice) || unitPrice < 0) {
        const error = new Error('سعر المنتج غير صحيح.');
        error.statusCode = 409;
        throw error;
      }

      const unitPriceCents = toCents(unitPrice);

      const subtotalCents = Math.round(
        (unitPriceCents * quantityHundredths) / 100
      );

      totalInCents += subtotalCents;

      finalItems.push({
        productId,
        priceId,
        productName,
        unitPrice: (unitPriceCents / 100).toFixed(2),
        quantity: (quantityHundredths / 100).toFixed(2),
        subtotal: (subtotalCents / 100).toFixed(2),
        subtotalCents,
        oldItem,
      });
    }

    // حذف المنتجات التي أزالها الموظف
    for (const oldItem of oldItems) {
      if (
        oldItem.product_id === null ||
        !productIds.has(Number(oldItem.product_id))
      ) {
        await connection.execute(
          `DELETE FROM order_items WHERE id = ? AND order_id = ?`,
          [oldItem.id, orderId]
        );
      }
    }

    // تحديث المنتجات القديمة وإضافة الجديدة
    for (const item of finalItems) {
      if (item.oldItem) {
        await connection.execute(
          `UPDATE order_items
           SET quantity = ?, subtotal = ?
           WHERE id = ? AND order_id = ?`,
          [
            item.quantity,
            item.subtotal,
            item.oldItem.id,
            orderId,
          ]
        );
      } else {
        await connection.execute(
          `INSERT INTO order_items (
            order_id,
            product_id,
            price_id,
            product_name,
            unit_price,
            quantity,
            subtotal
          ) VALUES (?, ?, ?, ?, ?, ?, ?)`,
          [
            orderId,
            item.productId,
            item.priceId,
            item.productName,
            item.unitPrice,
            item.quantity,
            item.subtotal,
          ]
        );
      }
    }

    const total = (totalInCents / 100).toFixed(2);

    // تحديث إجمالي الطلب وتسجيل الموظف
    await connection.execute(
      `UPDATE orders
       SET total = ?,
           updated_by = ?,
           updated_at = CURRENT_TIMESTAMP
       WHERE id = ?`,
      [total, employeeId, orderId]
    );

    await connection.commit();
    transactionStarted = false;

    const [updatedItems] = await connection.execute(
      `SELECT *
       FROM order_items
       WHERE order_id = ?
       ORDER BY id ASC`,
      [orderId]
    );

    return res.json({
      success: true,
      message: 'تم تعديل الطلب بنجاح.',
      order: {
        id: orderId,
        total: Number(total),
        items: updatedItems,
      },
    });
  } catch (error) {
    if (connection && transactionStarted) {
      await connection.rollback();
    }

    console.error('Employee update order items error:', error);

    return res.status(error.statusCode || 500).json({
      success: false,
      message: error.message || 'فشل تعديل الطلب.',
    });
  } finally {
    if (connection) connection.release();
  }
});

// PATCH /employee/orders/:id/status
// تغيير حالة الطلب بالتسلسل المحدد

router.patch('/:id/status', async (req, res) => {
  let connection;

  try {
    const orderId = Number(req.params.id);
    const employeeId = req.user.userId;
    const newStatus = req.body?.status;

    if (!validOrderId(orderId)) {
      return res.status(400).json({
        success: false,
        message: 'رقم الطلب غير صحيح.',
      });
    }

    const transitions = {
      new: 'processing',
      processing: 'out_for_delivery',
      out_for_delivery: 'delivered',
    };

    connection = await db.getConnection();
    await connection.beginTransaction();

    const [orders] = await connection.execute(
      `SELECT id, status
       FROM orders
       WHERE id = ?
       FOR UPDATE`,
      [orderId]
    );

    if (orders.length === 0) {
      await connection.rollback();

      return res.status(404).json({
        success: false,
        message: 'الطلب غير موجود.',
      });
    }

    const currentStatus = orders[0].status;

    if (currentStatus === newStatus) {
      await connection.commit();

      return res.json({
        success: true,
        message: 'حالة الطلب لم تتغير.',
        status: currentStatus,
      });
    }

    if (transitions[currentStatus] !== newStatus) {
      await connection.rollback();

      return res.status(409).json({
        success: false,
        message: 'لا يمكن الانتقال إلى هذه الحالة من الحالة الحالية.',
        current_status: currentStatus,
        requested_status: newStatus,
      });
    }

    await connection.execute(
      `UPDATE orders
       SET status = ?,
           updated_by = ?,
           updated_at = CURRENT_TIMESTAMP
       WHERE id = ?`,
      [newStatus, employeeId, orderId]
    );

    await connection.commit();

    return res.json({
      success: true,
      message: 'تم تحديث حالة الطلب بنجاح.',
      status: newStatus,
    });
  } catch (error) {
    if (connection) {
      await connection.rollback();
    }

    console.error('Employee update order status error:', error);

    return res.status(500).json({
      success: false,
      message: 'حدث خطأ أثناء تحديث حالة الطلب.',
    });
  } finally {
    if (connection) connection.release();
  }
});
// PATCH /employee/orders/:id/payment-status

router.patch('/:id/payment-status', async (req, res) => {
  let connection;

  try {
    const orderId = Number(req.params.id);
    const employeeId = req.user.userId;

    if (!validOrderId(orderId)) {
      return res.status(400).json({
        success: false,
        message: 'رقم الطلب غير صحيح.',
      });
    }

    connection = await db.getConnection();
    await connection.beginTransaction();

    const [orders] = await connection.execute(
      `SELECT id, status, payment_method, payment_status
       FROM orders
       WHERE id = ?
       FOR UPDATE`,
      [orderId]
    );

    if (orders.length === 0) {
      await connection.rollback();

      return res.status(404).json({
        success: false,
        message: 'الطلب غير موجود.',
      });
    }

    const order = orders[0];

    if (order.payment_status === 'paid') {
      await connection.rollback();

      return res.status(409).json({
        success: false,
        message: 'تم تأكيد الدفع بالفعل.',
      });
    }

    // الموظف يؤكد الدفع النقدي بعد استلام المبلغ
    if (order.payment_method !== 'cash') {
      await connection.rollback();

      return res.status(403).json({
        success: false,
        message: 'يجب التحقق من الدفع الإلكتروني قبل تأكيده.',
      });
    }

    if (order.status !== 'delivered') {
      await connection.rollback();

      return res.status(409).json({
        success: false,
        message: 'يجب تسليم الطلب أولاً.',
      });
    }

    await connection.execute(
      `UPDATE orders
       SET payment_status = 'paid',
           updated_by = ?,
           updated_at = CURRENT_TIMESTAMP
       WHERE id = ?`,
      [employeeId, orderId]
    );

    await connection.commit();

    return res.json({
      success: true,
      message: 'تم تأكيد الدفع بنجاح.',
      payment_status: 'paid',
    });

  } catch (error) {
    if (connection) await connection.rollback();

   console.error(
  'Employee update order status error:',
  error.message,
  error.code,
  error.sqlMessage
);
    return res.status(500).json({
      success: false,
      message: 'حدث خطأ أثناء تأكيد الدفع.',
    });

  } finally {
    if (connection) connection.release();
  }
});

module.exports = router;
