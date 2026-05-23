const pool = require('../config/db');

async function findByPhone(phone) {
  const [rows] = await pool.query('SELECT * FROM users WHERE phone = ?', [phone]);
  return rows[0] || null;
}

async function findById(id) {
  const [rows] = await pool.query('SELECT id, phone, unique_name, created_at, last_login_at FROM users WHERE id = ?', [id]);
  return rows[0] || null;
}

async function create(phone, uniqueName) {
  const [result] = await pool.query(
    'INSERT INTO users (phone, unique_name, last_login_at) VALUES (?, ?, NOW())',
    [phone, uniqueName]
  );
  return result.insertId;
}

async function updateLoginTime(id) {
  await pool.query('UPDATE users SET last_login_at = NOW() WHERE id = ?', [id]);
}

module.exports = { findByPhone, findById, create, updateLoginTime };
