const express = require('express');
const { success, fail } = require('../utils/response');
const { userAuth } = require('../middleware/auth');
const locationModel = require('../models/location');
const groupModel = require('../models/group');

const router = express.Router();

// 上传坐标（需要登录）
router.post('/upload', userAuth, async (req, res) => {
  const { latitude, longitude } = req.body;
  console.log(`[LOCATION] 上传请求 - 用户: ${req.user.id} (${req.user.phone || ''}), 坐标: (${latitude}, ${longitude})`);
  if (latitude == null || longitude == null) {
    console.log(`[LOCATION] 上传失败 - 参数不完整`);
    return fail(res, '坐标参数不完整');
  }
  if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
    console.log(`[LOCATION] 上传失败 - 坐标范围不合法`);
    return fail(res, '坐标范围不合法');
  }

  try {
    await locationModel.upload(req.user.id, latitude, longitude);
    console.log(`[LOCATION] 上传成功 - 用户: ${req.user.id}`);
    return success(res, null, '坐标上传成功');
  } catch (err) {
    console.log(`[LOCATION] 上传失败 - DB错误: ${err.message}`);
    return fail(res, '上传失败');
  }
});

// 获取某用户最新坐标（需要同群组）
router.get('/:userId', userAuth, async (req, res) => {
  const targetUserId = parseInt(req.params.userId);
  console.log(`[LOCATION] 查询最新坐标 - 请求者: ${req.user.id}, 目标: ${targetUserId}`);

  if (req.user.id === targetUserId) {
    const loc = await locationModel.getLatest(targetUserId);
    console.log(`[LOCATION] 查询自己 - 结果: ${loc ? `(${loc.latitude}, ${loc.longitude})` : 'null'}`);
    return success(res, loc);
  }

  // 检查是否在同一群组
  const myGroups = await groupModel.getUserGroups(req.user.id);
  const targetGroups = await groupModel.getUserGroups(targetUserId);
  const commonGroup = myGroups.some(g1 => targetGroups.some(g2 => g2.id === g1.id));
  if (!commonGroup) {
    console.log(`[LOCATION] 查询失败 - 无权查看 (不在同一群组)`);
    return fail(res, '无权查看该用户位置', 403);
  }

  const loc = await locationModel.getLatest(targetUserId);
  console.log(`[LOCATION] 查询他人 - 结果: ${loc ? `(${loc.latitude}, ${loc.longitude})` : 'null'}`);
  return success(res, loc);
});

// 获取轨迹（最近12条记录）
router.get('/:userId/track', userAuth, async (req, res) => {
  const targetUserId = parseInt(req.params.userId);
  console.log(`[LOCATION] 查询轨迹 - 请求者: ${req.user.id}, 目标: ${targetUserId}`);

  // 同群组验证
  if (req.user.id !== targetUserId) {
    const myGroups = await groupModel.getUserGroups(req.user.id);
    const targetGroups = await groupModel.getUserGroups(targetUserId);
    const commonGroup = myGroups.some(g1 => targetGroups.some(g2 => g2.id === g1.id));
    if (!commonGroup) {
      console.log(`[LOCATION] 轨迹查询失败 - 无权查看`);
      return fail(res, '无权查看该用户轨迹', 403);
    }
  }

  const track = await locationModel.getTrack(targetUserId);
  console.log(`[LOCATION] 轨迹查询 - 结果: ${track.length} 条记录`);
  return success(res, track);
});

module.exports = router;
