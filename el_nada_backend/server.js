

require('dotenv').config();

const express = require('express');
const helmet = require('helmet');
const path = require('path');

// Database
const db = require('./config/database');

// Routes
const authRoutes = require('./routes/auth_routes');
const productsRoutes = require('./routes/products_routes');
const basketRoutes = require('./routes/basket_routes');
const ordersRoutes = require('./routes/orders_routes');
const companyRoutes = require('./routes/company_routes');
const employeeOrdersRoutes = require('./routes/employee_orders_routes');

console.log('All routes imported successfully');

const app = express();

// Security
app.disable('x-powered-by');

app.use(helmet());

// Body parser
app.use(express.json({ limit: '10kb' }));

// Uploaded images
app.use(
  '/uploads',
  express.static(path.join(__dirname, 'uploads'))
);


// Employee Test API


app.get('/employee/ping', (req, res) => {
  console.log('EMPLOYEE PING REQUEST RECEIVED');

  return res.status(200).json({
    success: true,
    message: 'Employee API is working',
  });
});


// Employee Orders APIs


app.use('/employee/orders', employeeOrdersRoutes);


// Backend Health Check


app.get('/health', (req, res) => {
  return res.json({
    success: true,
    message: 'El Nada Backend is running',
  });
});


// MySQL Connection Check


app.get('/health/db', async (req, res) => {
  try {
    await db.query('SELECT 1');

    return res.json({
      success: true,
      message: 'MySQL connected successfully',
    });
  } catch (error) {
    console.error('Database error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'MySQL connection failed',
    });
  }
});


// Authentication APIs


app.use('/auth', authRoutes);


// Products APIs


app.use('/products', productsRoutes);


// Basket APIs


app.use('/basket', basketRoutes);


// Customer Orders APIs


app.use('/orders', ordersRoutes);


// Company APIs


app.use('/company', companyRoutes);


// 404 Handler


app.use((req, res) => {
  return res.status(404).json({
    success: false,
    message: `API endpoint not found: ${req.method} ${req.originalUrl}`,
  });
});


// Server


const PORT = process.env.PORT || 3000;

app.listen(PORT, '0.0.0.0', () => {
  console.log('================================');
  console.log('El Nada Backend is running');
  console.log(`Server Port: ${PORT}`);
  console.log('Employee Orders API: Registered');
  console.log('Employee Ping API: Registered');
  console.log('================================');
});
