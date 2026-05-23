const nodemailer = require('nodemailer');

let transporter = null;

function getTransporter() {
  if (transporter) return transporter;
  if (process.env.SMTP_USER && process.env.SMTP_PASS) {
    transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST || 'smtp.qq.com',
      port: parseInt(process.env.SMTP_PORT) || 465,
      secure: true,
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASS,
      },
    });
  }
  return transporter;
}

async function sendBlacklistNotification(emails, blacklistEntry) {
  const tp = getTransporter();
  if (!tp) {
    console.log('[EMAIL] SMTP 未配置，跳过邮件发送');
    console.log(`[EMAIL] 模拟通知：用户 ${blacklistEntry.unique_name || blacklistEntry.phone} 进入黑名单`);
    return;
  }

  const mailOptions = {
    from: process.env.SMTP_USER,
    to: emails.join(','),
    subject: '[homecare] 新用户进入黑名单',
    text: `用户 ${blacklistEntry.unique_name || '未知'} (手机号: ${blacklistEntry.phone}) 于 ${new Date().toLocaleString()} 因连续密码错误进入黑名单。`,
  };

  try {
    await tp.sendMail(mailOptions);
    console.log('[EMAIL] 黑名单通知邮件已发送');
  } catch (err) {
    console.error('[EMAIL] 邮件发送失败:', err.message);
  }
}

module.exports = { sendBlacklistNotification };
