const jwt = require('jsonwebtoken');
const { fail } = require('../utils/response');

function userAuth(req, res, next) {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) return fail(res, '未登录', 401);

  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET);
    next();
  } catch {
    return fail(res, 'token 无效或已过期', 401);
  }
}

function adminAuth(req, res, next) {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) return fail(res, '未登录', 401);

  try {
    req.admin = jwt.verify(token, process.env.JWT_ADMIN_SECRET);
    next();
  } catch {
    return fail(res, 'token 无效或已过期', 401);
  }
}

module.exports = { userAuth, adminAuth };
