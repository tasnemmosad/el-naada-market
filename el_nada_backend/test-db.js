
// testConnection();
 require ('dotenv').config();
 const db = require ('./config/database');
 async function testConnection(){
  try {
    const [tables] = await db.query('SHOW TABLES');
    console.log('Database tables:' , tables);
    const [columns] = await db.query('DESCRIBE users');
    console.table(columns);
  }
  catch (error) {
    console.error(error.message);
  } finally {
    await db.end();
  }
 }
 testConnection();