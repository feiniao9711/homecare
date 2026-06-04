const pool = require('../config/db');
const { v4: uuidv4 } = require('uuid');

async function create(name, passwordHash, createdBy) {
  const id = uuidv4().slice(0, 8);
  await pool.query(
    'INSERT INTO groups_ (id, name, password_hash, created_by) VALUES (?, ?, ?, ?)',
    [id, name, passwordHash, createdBy]
  );
  return id;
}

async function findById(id) {
  const [rows] = await pool.query('SELECT * FROM groups_ WHERE id = ?', [id]);
  return rows[0] || null;
}

async function findByName(name) {
  const [rows] = await pool.query('SELECT * FROM groups_ WHERE name = ?', [name]);
  return rows[0] || null;
}

async function findAll() {
  const [rows] = await pool.query('SELECT * FROM groups_ ORDER BY created_at DESC');
  return rows;
}

async function updatePassword(id, passwordHash) {
  await pool.query('UPDATE groups_ SET password_hash = ? WHERE id = ?', [passwordHash, id]);
}

async function addMember(groupId, userId) {
  await pool.query(
    'INSERT IGNORE INTO user_groups (group_id, user_id) VALUES (?, ?)',
    [groupId, userId]
  );
}

async function removeMember(groupId, userId) {
  await pool.query(
    'DELETE FROM user_groups WHERE group_id = ? AND user_id = ?',
    [groupId, userId]
  );
}

async function getUserGroups(userId) {
  const [rows] = await pool.query(
    `SELECT g.*, ug.joined_at
     FROM groups_ g
     JOIN user_groups ug ON g.id = ug.group_id
     WHERE ug.user_id = ?
     ORDER BY ug.joined_at DESC`,
    [userId]
  );
  return rows;
}

async function getMembers(groupId) {
  const [rows] = await pool.query(
    `SELECT u.id, u.phone, u.unique_name,
            l.latitude, l.longitude, l.recorded_at AS last_location_at
     FROM user_groups ug
     JOIN users u ON ug.user_id = u.id
     LEFT JOIN (
       SELECT user_id, latitude, longitude, recorded_at,
              ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY recorded_at DESC) AS rn
         FROM locations
     ) l ON u.id = l.user_id AND l.rn = 1
     WHERE ug.group_id = ?
     ORDER BY u.unique_name`,
    [groupId]
  );
  return rows;
}

async function isMember(groupId, userId) {
  const [rows] = await pool.query(
    'SELECT 1 FROM user_groups WHERE group_id = ? AND user_id = ?',
    [groupId, userId]
  );
  return rows.length > 0;
}

module.exports = { create, findById, findByName, findAll, updatePassword, addMember, removeMember, getUserGroups, getMembers, isMember };
