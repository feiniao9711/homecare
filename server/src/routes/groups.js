const express = require('express');
const bcrypt = require('bcryptjs');
const { success, fail } = require('../utils/response');
const { userAuth } = require('../middleware/auth');
const groupModel = require('../models/group');
const blacklistModel = require('../models/blacklist');
const { sendBlacklistNotification } = require('../services/email');
const { sha512 } = require('../services/crypto');

const router = express.Router();

// 密码失败计数器（内存，5分钟过期）
const failCounts = new Map(); // key: `${phone}_${groupName}`, value: { count, expires }

function recordFail(phone, groupName) {
  const key = `${phone}_${groupName}`;
  const now = Date.now();
  const record = failCounts.get(key);
  if (!record || now > record.expires) {
    failCounts.set(key, { count: 1, expires: now + 5 * 60 * 1000 });
    return 1;
  }
  record.count += 1;
  return record.count;
}

function clearFails(phone, groupName) {
  failCounts.delete(`${phone}_${groupName}`);
}

// 添加黑名单并通知
async function addToBlacklist(phone, uniqueName, attemptedPassword) {
  await blacklistModel.add(phone, uniqueName, attemptedPassword);
  // 发送邮件通知管理员
  const pool = require('../config/db');
  const [emails] = await pool.query('SELECT email FROM notification_emails');
  const emailList = emails.map(e => e.email).filter(Boolean);
  if (emailList.length > 0) {
    await sendBlacklistNotification(emailList, { phone, unique_name: uniqueName });
  }
}

// 加入群组
router.post('/join', userAuth, async (req, res) => {
  const { group_name, password } = req.body;
  if (!group_name || !password) return fail(res, '参数不完整');

  const group = await groupModel.findByName(group_name);
  if (!group) return fail(res, '群组不存在');

  const isMember = await groupModel.isMember(group.id, req.user.id);
  if (isMember) return fail(res, '你已经是该群组的成员');

  const valid = bcrypt.compareSync(password, group.password_hash);
  if (!valid) {
    const failCount = recordFail(req.user.phone, group_name);
    if (failCount >= 3) {
      await addToBlacklist(req.user.phone, req.user.unique_name, password);
      clearFails(req.user.phone, group_name);
      return fail(res, '密码连续错误3次，你已被列入黑名单', 403);
    }
    return fail(res, `密码错误，还剩 ${3 - failCount} 次机会`);
  }

  clearFails(req.user.phone, group_name);
  await groupModel.addMember(group.id, req.user.id);
  return success(res, null, '加入群组成功');
});

// 我的群组列表
router.get('/my', userAuth, async (req, res) => {
  const groups = await groupModel.getUserGroups(req.user.id);
  return success(res, groups);
});

// 获取群组成员列表（含最新坐标）
router.get('/:id/members', userAuth, async (req, res) => {
  const groupId = req.params.id;
  const isMember = await groupModel.isMember(groupId, req.user.id);
  if (!isMember) return fail(res, '你不是该群组的成员', 403);

  const members = await groupModel.getMembers(groupId);
  return success(res, members);
});

module.exports = router;
