
// const jwt = require('jsonwebtoken');

// function authenticateToken(req, res, next) {
//   const authHeader = req.headers.authorization;

//   const token = authHeader?.startsWith('Bearer ')
//     ? authHeader.substring(7)
//     : null;

//   if (!token) {
//     return res.status(401).json({
//       message: 'يرجى تسجيل الدخول أولًا.',
//     });
//   }

//   try {
//     const decoded = jwt.verify(
//       token,
//       process.env.JWT_SECRET
//     );

//     req.user = decoded;
//     next();

//   } catch (error) {
//     return res.status(401).json({
//       message: 'جلسة تسجيل الدخول غير صالحة.',
//     });
//   }
// }

// module.exports = authenticateToken;

const jwt = require('jsonwebtoken');
const db = require('../config/database');

async function authenticateToken(req, res, next) {
  const authHeader = req.headers.authorization;

  const token = authHeader?.startsWith('Bearer ')
    ? authHeader.substring(7)
    : null;

  if (!token) {
    return res.status(401).json({
      message: 'يرجى تسجيل الدخول أولًا.',
    });
  }

  let decoded;

  try {
    decoded = jwt.verify(token, process.env.JWT_SECRET);
  } catch (error) {
    return res.status(401).json({
      message: 'جلسة تسجيل الدخول غير صالحة.',
    });
  }

  try {
    const [users] = await db.execute(
      `SELECT id, phone, type
       FROM users
       WHERE id = ?
       LIMIT 1`,
      [decoded.userId]
    );

    if (users.length === 0) {
      return res.status(401).json({
        message: 'المستخدم غير موجود.',
      });
    }

    req.user = {
      userId: users[0].id,
      phone: users[0].phone,
      type: users[0].type,
    };

    next();

  } catch (error) {
    console.error('Authentication error:', error.message);

    return res.status(500).json({
      message: 'تعذر التحقق من الحساب.',
    });
  }
}

module.exports = authenticateToken;
