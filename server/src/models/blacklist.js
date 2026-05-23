const pool = require('../config/db');
const { sha512 } = require('../services/crypto');

async function add(phone, uniqueName, attemptedPassword) {
  const hashed = sha512(attemptedPassword);
  await pool.query(
    'INSERT INTO blacklist (phone, unique_name, attempted_password_hash) VALUES (?, ?, ?)',
    [phone, uniqueName || null, hashed]
  );
}

async function isBlacklisted(phone) {
  const [rows] = await pool.query(
    'SELECT 1 FROM blacklist WHERE phone = ? AND created_at > DATE_SUB(NOW(), INTERVAL 3 DAY)',
    [phone]
  );
  return rows.length > 0;
}

async function findAll() {
  const [rows] = await pool.query(
    `SELECT id, phone, unique_name, created_at
     FROM blacklist
     WHERE created_at > DATE_SUB(NOW(), INTERVAL 3 DAY)
     ORDER BY created_at DESC`
  );
  return rows;
}

async function remove(id) {
  await pool.query('DELETE FROM blacklist WHERE id = ?', [id]);
}

async function cleanup() {
  const [result] = await pool.query(
    'DELETE FROM blacklist WHERE created_at < DATE_SUB(NOW(), INTERVAL 3 DAY)'
  );
  return result.affectedRows;
}

// 获取最近添加的黑名单记录（用于邮件通知）
async function getLatestEntry(phone) {
  const [rows] = await pool.query(
    'SELECT * FROM blacklist WHERE phone = ? ORDER BY created_at DESC LIMIT 1',
    [phone]
  );
  return rows[0] || null;
}

module.exports = { add, isBlacklisted, findAll, remove, cleanup, getLatestEntry };
