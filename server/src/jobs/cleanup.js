const cron = require('node-cron');
const locationModel = require('../models/location');
const blacklistModel = require('../models/blacklist');

function startCleanupJobs() {
  // 每天凌晨清理：坐标保留6小时，黑名单保留3天
  cron.schedule('0 0 * * *', async () => {
    try {
      const locCount = await locationModel.cleanup(6);
      const blCount = await blacklistModel.cleanup();
      console.log(`[CLEANUP] 清理坐标 ${locCount} 条，清理黑名单 ${blCount} 条`);
    } catch (err) {
      console.error('[CLEANUP] 清理任务失败:', err.message);
    }
  });

  // 同时每30分钟清理一次过期坐标（兜底）
  cron.schedule('*/30 * * * *', async () => {
    try {
      const count = await locationModel.cleanup(6);
      if (count > 0) {
        console.log(`[CLEANUP] 清理过期坐标 ${count} 条`);
      }
    } catch (err) {
      console.error('[CLEANUP] 坐标清理失败:', err.message);
    }
  });

  console.log('[CLEANUP] 定时清理任务已启动');
}

module.exports = { startCleanupJobs };
