const express = require('express');
const { success, fail } = require('../utils/response');
const { userAuth } = require('../middleware/auth');
const locationModel = require('../models/location');
const groupModel = require('../models/group');

const router = express.Router();

// 上传坐标（需要登录）
router.post('/upload', userAuth, async (req, res) => {
  const { latitude, longitude } = req.body;
  if (latitude == null || longitude == null) {
    return fail(res, '坐标参数不完整');
  }
  if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
    return fail(res, '坐标范围不合法');
  }

  await locationModel.upload(req.user.id, latitude, longitude);
  return success(res, null, '坐标上传成功');
});

// 获取某用户最新坐标（需要同群组）
router.get('/:userId', userAuth, async (req, res) => {
  const targetUserId = parseInt(req.params.userId);
  if (req.user.id === targetUserId) {
    const loc = await locationModel.getLatest(targetUserId);
    return success(res, loc);
  }

  // 检查是否在同一群组
  const myGroups = await groupModel.getUserGroups(req.user.id);
  const targetGroups = await groupModel.getUserGroups(targetUserId);
  const commonGroup = myGroups.some(g1 => targetGroups.some(g2 => g2.id === g1.id));
  if (!commonGroup) return fail(res, '无权查看该用户位置', 403);

  const loc = await locationModel.getLatest(targetUserId);
  return success(res, loc);
});

// 获取轨迹（最近12条记录）
router.get('/:userId/track', userAuth, async (req, res) => {
  const targetUserId = parseInt(req.params.userId);

  // 同群组验证
  if (req.user.id !== targetUserId) {
    const myGroups = await groupModel.getUserGroups(req.user.id);
    const targetGroups = await groupModel.getUserGroups(targetUserId);
    const commonGroup = myGroups.some(g1 => targetGroups.some(g2 => g2.id === g1.id));
    if (!commonGroup) return fail(res, '无权查看该用户轨迹', 403);
  }

  const track = await locationModel.getTrack(targetUserId);
  return success(res, track);
});

module.exports = router;
