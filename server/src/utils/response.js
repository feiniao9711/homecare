function success(res, data = null, message = 'ok') {
  return res.json({ code: 0, message, data });
}

function fail(res, message = 'error', code = 1) {
  return res.json({ code, message, data: null });
}

module.exports = { success, fail };
