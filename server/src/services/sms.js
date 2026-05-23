// 开发模式：短信验证码固定为 1234
const DEV_CODE = '1234';
const codeStore = new Map(); // phone -> { code, expires }

function sendCode(phone) {
  const code = DEV_CODE;
  codeStore.set(phone, { code, expires: Date.now() + 5 * 60 * 1000 });
  console.log(`[SMS] 发送验证码到 ${phone}: ${code}`);
  return true;
}

function verifyCode(phone, code) {
  // 开发模式：1234 永远有效
  if (code === DEV_CODE) return true;

  const record = codeStore.get(phone);
  if (!record) return false;
  if (Date.now() > record.expires) {
    codeStore.delete(phone);
    return false;
  }
  if (record.code !== code) return false;
  codeStore.delete(phone);
  return true;
}

module.exports = { sendCode, verifyCode };
