

const express = require('express');
const db = require('../config/database');

const authenticateToken = require('../middleware/auth_middleware');
const authorizeRoles = require('../middleware/authorize_roles');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const crypto = require('crypto');

const router = express.Router();

const uploadDir = path.join(__dirname, '../uploads');

if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },

  filename: (req, file, cb) => {
    const extension = path.extname(file.originalname).toLowerCase();

    cb(null, `${crypto.randomUUID()}${extension}`);
  },
});

const upload = multer({
  storage,

  limits: {
    fileSize: 5 * 1024 * 1024,
  },

  fileFilter: (req, file, cb) => {
    const allowedTypes = [
      'image/jpeg',
      'image/png',
      'image/webp',
    ];

    if (!allowedTypes.includes(file.mimetype)) {
      return cb(new Error('نوع الصورة غير مدعوم'));
    }

    cb(null, true);
  },
});



// GET /products
// Public: Get all available products

router.get('/', async (req, res) => {
  try {
    const [products] = await db.execute(`
      SELECT
        p.id,
        p.name_en,
        p.name_ar,
        p.category,
        p.unit_of_msr_po,
        p.unit_of_msr_so,
        p.photo_url,
        p.in_stock,
        (
          SELECT pp.unit_price
          FROM product_prices pp
          WHERE pp.product_id = p.id
          ORDER BY pp.valid_from DESC, pp.id DESC
          LIMIT 1
        ) AS unit_price
      FROM products p
      WHERE p.in_stock = 1
      ORDER BY p.id DESC
    `);

    return res.status(200).json({
      success: true,
      count: products.length,
      products,
    });

  } catch (error) {
    console.error('Get products error:', error);

    return res.status(500).json({
      success: false,
      message: 'تعذر جلب المنتجات.',
    });
  }
});


// GET /products/admin/all
// Admin: Get ALL products including unavailable

router.get(
  '/admin/all',
  authenticateToken,
  authorizeRoles('admin'),
  async (req, res) => {
    try {
      const [products] = await db.execute(`
        SELECT
          p.id,
          p.name_en,
          p.name_ar,
          p.category,
          p.unit_of_msr_po,
          p.unit_of_msr_so,
          p.photo_url,
          p.in_stock,
          (
            SELECT pp.unit_price
            FROM product_prices pp
            WHERE pp.product_id = p.id
            ORDER BY pp.valid_from DESC, pp.id DESC
            LIMIT 1
          ) AS unit_price
        FROM products p
        ORDER BY p.id DESC
      `);

      return res.status(200).json({
        success: true,
        count: products.length,
        products,
      });

    } catch (error) {
      console.error('Admin get products error:', error);

      return res.status(500).json({
        success: false,
        message: 'تعذر جلب المنتجات.',
      });
    }
  }
);



// GET /products/:id
// Public: Get product details

router.get('/:id', async (req, res) => {
  try {
    const productId = Number(req.params.id);

    if (!Number.isInteger(productId) || productId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'رقم المنتج غير صحيح.',
      });
    }

    const [products] = await db.execute(`
      SELECT
        p.id,
        p.name_en,
        p.name_ar,
        p.category,
        p.unit_of_msr_po,
        p.unit_of_msr_so,
        p.photo_url,
        p.in_stock,
        (
          SELECT pp.unit_price
          FROM product_prices pp
          WHERE pp.product_id = p.id
          ORDER BY pp.valid_from DESC, pp.id DESC
          LIMIT 1
        ) AS unit_price
      FROM products p
      WHERE p.id = ?
      LIMIT 1
    `, [productId]);

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'المنتج غير موجود.',
      });
    }

    return res.status(200).json({
      success: true,
      product: products[0],
    });

  } catch (error) {
    console.error('Get product error:', error);

    return res.status(500).json({
      success: false,
      message: 'تعذر جلب المنتج.',
    });
  }
});



// POST /products
// Admin: Create product + initial price

router.post(
  '/',
  authenticateToken,
  authorizeRoles('admin'),
  async (req, res) => {

    const {
      name_en,
      name_ar,
      category,
      unit_of_msr_po,
      unit_of_msr_so,
      photo_url,
      in_stock,
      unit_price,
    } = req.body;

    const userId = req.user.userId;
    const price = Number(unit_price);

    if (
      typeof name_en !== 'string' || !name_en.trim() ||
      typeof name_ar !== 'string' || !name_ar.trim() ||
      typeof category !== 'string' || !category.trim() ||
      typeof unit_of_msr_po !== 'string' || !unit_of_msr_po.trim() ||
      typeof unit_of_msr_so !== 'string' || !unit_of_msr_so.trim() ||
      !Number.isFinite(price) ||
      price <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'يرجى إدخال بيانات المنتج والسعر بشكل صحيح.',
      });
    }

    if (
      name_en.length > 100 ||
      name_ar.length > 100 ||
      category.length > 10 ||
      unit_of_msr_po.length > 10 ||
      unit_of_msr_so.length > 10
    ) {
      return res.status(400).json({
        success: false,
        message: 'بعض البيانات تجاوزت الحد المسموح.',
      });
    }

    let connection;

    try {
      connection = await db.getConnection();

      await connection.beginTransaction();

      // Insert product
      const [result] = await connection.execute(
        `INSERT INTO products (
          name_en,
          name_ar,
          category,
          unit_of_msr_po,
          unit_of_msr_so,
          photo_url,
          in_stock,
          created_by,
          updated_by
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          name_en.trim(),
          name_ar.trim(),
          category.trim(),
          unit_of_msr_po.trim(),
          unit_of_msr_so.trim(),
          photo_url || null,
          in_stock === false || in_stock === 0 ? 0 : 1,
          userId,
          userId,
        ]
      );

      const productId = result.insertId;

      // Insert initial product price
      // IMPORTANT: updated_by is required in your database
      await connection.execute(
        `INSERT INTO product_prices (
          product_id,
          unit_price,
          created_by,
          updated_by
        ) VALUES (?, ?, ?, ?)`,
        [
          productId,
          price,
          userId,
          userId,
        ]
      );

      await connection.commit();

      return res.status(201).json({
        success: true,
        message: 'تم إضافة المنتج وسعره بنجاح.',
        productId,
      });

    } catch (error) {
      if (connection) {
        await connection.rollback();
      }

      console.error('Create product error:', error);

      return res.status(500).json({
        success: false,
        message: 'تعذر إضافة المنتج.',
      });

    } finally {
      if (connection) {
        connection.release();
      }
    }
  }
);



// PUT /products/:id
// Admin: Update product information

router.put(
  '/:id',
  authenticateToken,
  authorizeRoles('admin'),
  async (req, res) => {

    const productId = Number(req.params.id);

    if (!Number.isInteger(productId) || productId <= 0) {
      return res.status(400).json({
        success: false,
        message: 'رقم المنتج غير صحيح.',
      });
    }

    const {
      name_en,
      name_ar,
      category,
      unit_of_msr_po,
      unit_of_msr_so,
      photo_url,
      in_stock,
    } = req.body;

    if (
      typeof name_en !== 'string' || !name_en.trim() ||
      typeof name_ar !== 'string' || !name_ar.trim() ||
      typeof category !== 'string' || !category.trim() ||
      typeof unit_of_msr_po !== 'string' || !unit_of_msr_po.trim() ||
      typeof unit_of_msr_so !== 'string' || !unit_of_msr_so.trim() ||
      typeof in_stock !== 'boolean'
    ) {
      return res.status(400).json({
        success: false,
        message: 'بيانات المنتج غير مكتملة.',
      });
    }

    if (
      name_en.length > 100 ||
      name_ar.length > 100 ||
      category.length > 10 ||
      unit_of_msr_po.length > 10 ||
      unit_of_msr_so.length > 10
    ) {
      return res.status(400).json({
        success: false,
        message: 'بعض البيانات تجاوزت الحد المسموح.',
      });
    }

    try {
      const [result] = await db.execute(
        `UPDATE products
         SET name_en = ?,
             name_ar = ?,
             category = ?,
             unit_of_msr_po = ?,
             unit_of_msr_so = ?,
             photo_url = ?,
             in_stock = ?,
             updated_by = ?
         WHERE id = ?`,
        [
          name_en.trim(),
          name_ar.trim(),
          category.trim(),
          unit_of_msr_po.trim(),
          unit_of_msr_so.trim(),
          photo_url || null,
          in_stock ? 1 : 0,
          req.user.userId,
          productId,
        ]
      );

      if (result.affectedRows === 0) {
        const [existing] = await db.execute(
          'SELECT id FROM products WHERE id = ?',
          [productId]
        );

        if (existing.length === 0) {
          return res.status(404).json({
            success: false,
            message: 'المنتج غير موجود.',
          });
        }
      }

      return res.status(200).json({
        success: true,
        message: 'تم تعديل المنتج بنجاح.',
      });

    } catch (error) {
      console.error('Update product error:', error);

      return res.status(500).json({
        success: false,
        message: 'تعذر تعديل المنتج.',
      });
    }
  }
);



// POST /products/:id/prices
// Admin: Add a new product price

router.post(
  '/:id/prices',
  authenticateToken,
  authorizeRoles('admin'),
  async (req, res) => {

    const productId = Number(req.params.id);
    const price = Number(req.body.unit_price);

    if (
      !Number.isInteger(productId) ||
      productId <= 0 ||
      !Number.isFinite(price) ||
      price <= 0
    ) {
      return res.status(400).json({
        success: false,
        message: 'رقم المنتج أو السعر غير صحيح.',
      });
    }

    try {
      const [products] = await db.execute(
        'SELECT id FROM products WHERE id = ? LIMIT 1',
        [productId]
      );

      if (products.length === 0) {
        return res.status(404).json({
          success: false,
          message: 'المنتج غير موجود.',
        });
      }

      const [result] = await db.execute(
        `INSERT INTO product_prices (
          product_id,
          unit_price,
          created_by,
          updated_by
        ) VALUES (?, ?, ?, ?)`,
        [
          productId,
          price,
          req.user.userId,
          req.user.userId,
        ]
      );

      return res.status(201).json({
        success: true,
        message: 'تم إضافة السعر الجديد بنجاح.',
        priceId: result.insertId,
      });

    } catch (error) {
      console.error('Add product price error:', error);

      return res.status(500).json({
        success: false,
        message: 'تعذر إضافة السعر.',
      });
    }
  }
);


// POST /products/upload-image
// Admin: Upload product image


router.post(
  '/upload-image',
  authenticateToken,
  authorizeRoles('admin'),
  (req, res, next) => {
    upload.single('image')(req, res, (error) => {
      if (error) {
        return res.status(400).json({
          success: false,
          message: error.message,
        });
      }

      next();
    });
  },
  (req, res) => {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'يرجى اختيار صورة.',
      });
    }

    const baseUrl = process.env.PUBLIC_BASE_URL;

    if (!baseUrl) {
      return res.status(500).json({
        success: false,
        message: 'رابط السيرفر غير مضبوط.',
      });
    }

    const photoUrl =
      `${baseUrl}/uploads/${req.file.filename}`;

    return res.status(201).json({
      success: true,
      message: 'تم رفع الصورة بنجاح.',
      photo_url: photoUrl,
    });
  }
);


module.exports = router;
