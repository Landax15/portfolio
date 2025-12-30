import mysql from 'mysql2/promise';

export const db = await mysql.createConnection({
  host: 'localhost',
  user: 'root',        // اسم المستخدم الافتراضي في phpMyAdmin
  password: '',        // خليه فارغ إذا ما عندكش كلمة مرور
  database: 'airlink_db'
});
