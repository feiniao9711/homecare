# homecare - 家庭定位共享 App

## 技术栈
- **后端**: Node.js + Express 5 + MySQL 8 (server/)
- **移动端**: Flutter 3.x (app/)
- **管理端**: 纯 HTML/CSS/JS (server/web/)

## 开发环境
- MySQL: localhost:3306, root/123456, database: homecare
- 后端: `cd server && npm start` → https://localhost:3443
- 管理 Web: https://localhost:3443/admin/login
- 管理员: admin / admin123
- 验证码: 开发模式固定 1234

## 项目结构
```
homecare/
├── server/          # 后端 API + Web 管理
│   └── src/
│       ├── app.js           # Express entry
│       ├── config/db.js     # MySQL pool
│       ├── middleware/auth.js
│       ├── routes/          # auth, groups, locations, admin
│       ├── models/          # user, group, location, blacklist
│       ├── services/        # sms, email, crypto
│       └── jobs/cleanup.js  # 定时清理
├── app/             # Flutter 移动端
│   └── lib/
│       ├── main.dart
│       ├── config/  # api, theme
│       ├── models/  # user, group, location, member
│       ├── services/ # api, auth, location
│       ├── providers/ # auth, group, location
│       └── screens/  # login, register, home, group_detail, member_detail, map
└── Requirement.md   # 需求文档
```

## API 端点
| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/auth/send-code | 发送验证码 |
| POST | /api/auth/login | 登录 |
| POST | /api/auth/register | 设置唯一ID |
| POST | /api/groups/join | 加入群组 |
| GET | /api/groups/my | 我的群组 |
| GET | /api/groups/:id/members | 成员列表 |
| POST | /api/locations/upload | 上传坐标 |
| GET | /api/locations/:id | 最新坐标 |
| GET | /api/locations/:id/track | 轨迹 |
| POST | /api/admin/login | 管理员登录 |
| POST | /api/admin/groups | 创建群组 |
| PUT | /api/admin/groups/:id | 更新密码 |
| GET | /api/admin/blacklist | 黑名单 |

## 数据库表
users, admins, groups_, user_groups, locations, blacklist, notification_emails
