const pool = require('../config/db');

async function upload(userId, latitude, longitude) {
  await pool.query(
    'INSERT INTO locations (user_id, latitude, longitude) VALUES (?, ?, ?)',
    [userId, latitude, longitude]
  );
}

async function getLatest(userId) {
  const [rows] = await pool.query(
    'SELECT latitude, longitude, recorded_at FROM locations WHERE user_id = ? ORDER BY recorded_at DESC LIMIT 1',
    [userId]
  );
  return rows[0] || null;
}

async function getTrack(userId, limit = 12) {
  const [rows] = await pool.query(
    'SELECT latitude, longitude, recorded_at FROM locations WHERE user_id = ? ORDER BY recorded_at DESC LIMIT ?',
    [userId, limit]
  );
  return rows.reverse();
}

async function cleanup(olderThanHours = 6) {
  const [result] = await pool.query(
    'DELETE FROM locations WHERE recorded_at < DATE_SUB(NOW(), INTERVAL ? HOUR)',
    [olderThanHours]
  );
  return result.affectedRows;
}

module.exports = { upload, getLatest, getTrack, cleanup };
