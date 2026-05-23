const express = require('express');
const jwt = require('jsonwebtoken');
const { success, fail } = require('../utils/response');
const userModel = require('../models/user');
const blacklistModel = require('../models/blacklist');
const { sendCode, verifyCode } = require('../services/sms');

const router = express.Router();

// 发送短信验证码
router.post('/send-code', async (req, res) => {
  const { phone } = req.body;
  if (!phone || !/^1[3-9]\d{9}$/.test(phone)) {
    return fail(res, '手机号格式不正确');
  }

  const blacklisted = await blacklistModel.isBlacklisted(phone);
  if (blacklisted) {
    return fail(res, '该手机号已被列入黑名单', 403);
  }

  sendCode(phone);
  // 开发模式返回验证码（生产环境去掉）
  return success(res, { code: '1234' }, '验证码已发送（开发模式）');
});

// 验证码登录 / 注册
router.post('/login', async (req, res) => {
  const { phone, code } = req.body;
  if (!phone || !code) return fail(res, '参数不完整');

  const blacklisted = await blacklistModel.isBlacklisted(phone);
  if (blacklisted) return fail(res, '该手机号已被列入黑名单', 403);

  if (!verifyCode(phone, code)) return fail(res, '验证码错误');

  let user = await userModel.findByPhone(phone);

  if (!user) {
    // 新用户，需要先注册设置唯一ID
    return success(res, { need_register: true, phone }, '请设置您的唯一ID');
  }

  await userModel.updateLoginTime(user.id);
  const token = jwt.sign(
    { id: user.id, phone: user.phone, unique_name: user.unique_name },
    process.env.JWT_SECRET,
    { expiresIn: '30d' }
  );

  return success(res, { token, user: { id: user.id, unique_name: user.unique_name, phone: user.phone } });
});

// 首次注册设置唯一ID
router.post('/register', async (req, res) => {
  const { phone, unique_name } = req.body;
  if (!phone || !unique_name) return fail(res, '参数不完整');
  if (unique_name.trim().length < 1 || unique_name.trim().length > 50) {
    return fail(res, '唯一ID长度需在1-50个字符之间');
  }

  const blacklisted = await blacklistModel.isBlacklisted(phone);
  if (blacklisted) return fail(res, '该手机号已被列入黑名单', 403);

  let user = await userModel.findByPhone(phone);
  if (user) return fail(res, '该手机号已注册');

  const userId = await userModel.create(phone, unique_name.trim());
  const token = jwt.sign(
    { id: userId, phone, unique_name: unique_name.trim() },
    process.env.JWT_SECRET,
    { expiresIn: '30d' }
  );

  return success(res, { token, user: { id: userId, unique_name: unique_name.trim(), phone } }, '注册成功');
});

module.exports = router;
