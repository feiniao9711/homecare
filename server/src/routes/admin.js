const express = require('express');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const { success, fail } = require('../utils/response');
const { adminAuth } = require('../middleware/auth');
const pool = require('../config/db');
const groupModel = require('../models/group');
const blacklistModel = require('../models/blacklist');

const router = express.Router();

// 管理员登录
router.post('/login', async (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) return fail(res, '参数不完整');

  const [rows] = await pool.query('SELECT * FROM admins WHERE username = ?', [username]);
  const admin = rows[0];
  if (!admin) return fail(res, '用户名或密码错误');

  const valid = bcrypt.compareSync(password, admin.password_hash);
  if (!valid) return fail(res, '用户名或密码错误');

  const token = jwt.sign(
    { id: admin.id, username: admin.username, is_admin: true },
    process.env.JWT_ADMIN_SECRET,
    { expiresIn: '24h' }
  );

  return success(res, { token, admin: { id: admin.id, username: admin.username } });
});

// 创建群组
router.post('/groups', adminAuth, async (req, res) => {
  const { name, password } = req.body;
  if (!name || !password) return fail(res, '参数不完整');
  if (password.length < 4) return fail(res, '群组密码至少4个字符');

  const existing = await groupModel.findByName(name);
  if (existing) return fail(res, '群组名称已存在');

  const passwordHash = bcrypt.hashSync(password, 10);
  const groupId = await groupModel.create(name, passwordHash, req.admin.id);
  return success(res, { group_id: groupId, name, password }, '群组创建成功');
});

// 获取所有群组
router.get('/groups', adminAuth, async (req, res) => {
  const groups = await groupModel.findAll();
  return success(res, groups);
});

// 更新群组密码
router.put('/groups/:id', adminAuth, async (req, res) => {
  const { new_password } = req.body;
  if (!new_password || new_password.length < 4) return fail(res, '新密码至少4个字符');

  const group = await groupModel.findById(req.params.id);
  if (!group) return fail(res, '群组不存在');

  const passwordHash = bcrypt.hashSync(new_password, 10);
  await groupModel.updatePassword(req.params.id, passwordHash);
  return success(res, null, '群组密码已更新');
});

// 踢出成员
router.delete('/groups/:id/members/:userId', adminAuth, async (req, res) => {
  const { id, userId } = req.params;
  const group = await groupModel.findById(id);
  if (!group) return fail(res, '群组不存在');

  await groupModel.removeMember(id, parseInt(userId));
  return success(res, null, '成员已踢出');
});

// 获取黑名单
router.get('/blacklist', adminAuth, async (req, res) => {
  const list = await blacklistModel.findAll();
  return success(res, list);
});

// 手动添加黑名单
router.post('/blacklist', adminAuth, async (req, res) => {
  const { phone, unique_name } = req.body;
  if (!phone) return fail(res, '手机号不能为空');

  await blacklistModel.add(phone, unique_name || null, 'manual_by_admin');
  return success(res, null, '已加入黑名单');
});

// 移除黑名单
router.delete('/blacklist/:id', adminAuth, async (req, res) => {
  await blacklistModel.remove(parseInt(req.params.id));
  return success(res, null, '已移除黑名单');
});

// 设置通知邮箱
router.put('/email', adminAuth, async (req, res) => {
  const { email } = req.body;
  if (!email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return fail(res, '邮箱格式不正确');
  }

  // 替换所有邮箱为新的单个邮箱（简单策略）
  await pool.query('DELETE FROM notification_emails');
  await pool.query('INSERT INTO notification_emails (email) VALUES (?)', [email]);
  return success(res, null, '通知邮箱已设置');
});

// 获取通知邮箱
router.get('/email', adminAuth, async (req, res) => {
  const [rows] = await pool.query('SELECT * FROM notification_emails');
  return success(res, rows);
});

module.exports = router;
