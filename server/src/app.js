require('dotenv').config();
const express = require('express');
const https = require('https');
const http = require('http');
const fs = require('fs');
const path = require('path');
const cors = require('cors');
const rateLimit = require('express-rate-limit');

const authRoutes = require('./routes/auth');
const groupRoutes = require('./routes/groups');
const locationRoutes = require('./routes/locations');
const adminRoutes = require('./routes/admin');
const { startCleanupJobs } = require('./jobs/cleanup');

const app = express();

// 中间件
app.use(cors());
app.use(express.json());

// 请求日志中间件
app.use((req, res, next) => {
  const start = Date.now();
  res.on('finish', () => {
    const ms = Date.now() - start;
    // 跳过静态文件请求的日志
    if (!req.path.startsWith('/api/')) return;
    console.log(`[API] ${req.method} ${req.path} → ${res.statusCode} (${ms}ms)`);
    if (req.method === 'POST' && req.body && Object.keys(req.body).length > 0) {
      // 只打印关键字段，不打印敏感信息
      const { latitude, longitude, ...rest } = req.body;
      if (latitude != null || longitude != null) {
        console.log(`  └ body: { latitude: ${latitude}, longitude: ${longitude} }`);
      } else {
        console.log(`  └ body: ${JSON.stringify(rest)}`);
      }
    }
  });
  next();
});

// 全局速率限制
const limiter = rateLimit({
  windowMs: 1 * 60 * 1000, // 1分钟
  max: 100,
  message: { code: 429, message: '请求过于频繁' },
});
app.use('/api/', limiter);

// API 路由
app.use('/api/auth', authRoutes);
app.use('/api/groups', groupRoutes);
app.use('/api/locations', locationRoutes);
app.use('/api/admin', adminRoutes);

// 健康检查
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', time: new Date().toISOString() });
});

// Web 管理端路由
app.get('/admin/login', (req, res) => {
  res.sendFile(path.join(__dirname, '..', 'web', 'login.html'));
});
app.get('/admin/dashboard', (req, res) => {
  res.sendFile(path.join(__dirname, '..', 'web', 'dashboard.html'));
});
app.get('/admin', (req, res) => {
  res.redirect('/admin/login');
});

// Web 管理端静态文件
app.use('/admin', express.static(path.join(__dirname, '..', 'web')));

// 全局错误处理
app.use((err, req, res, next) => {
  console.error('[ERROR]', err.message || err);
  res.status(err.status || 500).json({ code: 500, message: err.message || '服务器内部错误' });
});

// 启动定时清理任务
startCleanupJobs();

// 启动服务
const PORT = parseInt(process.env.PORT) || 3443;

function startServer() {
  const certPath = path.join(__dirname, '..', 'certs');
  const keyFile = path.join(certPath, 'server.key');
  const crtFile = path.join(certPath, 'server.crt');

  if (fs.existsSync(keyFile) && fs.existsSync(crtFile)) {
    const httpsOptions = {
      key: fs.readFileSync(keyFile),
      cert: fs.readFileSync(crtFile),
    };
    https.createServer(httpsOptions, app).listen(PORT, () => {
      console.log(`[SERVER] HTTPS 服务已启动: https://localhost:${PORT}`);
      console.log(`[SERVER] Web 管理端: https://localhost:${PORT}/admin/login`);
    });
  } else {
    // 无证书时使用 HTTP（开发模式）
    http.createServer(app).listen(PORT, () => {
      console.log(`[SERVER] HTTP 服务已启动: http://localhost:${PORT}`);
      console.log(`[SERVER] Web 管理端: http://localhost:${PORT}/admin/login`);
      console.log('[SERVER] 警告: 未配置 SSL 证书，使用 HTTP 模式');
    });
  }
}

startServer();
