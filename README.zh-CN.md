# RuoYi-Lin

基于纯 Lin 语言打造的企业级 RBAC 后台管理系统，**100% 兼容 RuoYi-Vue v3.9.2 REST 接口契约**。后端架设于 [`lin-community/web-kit`](https://github.com/lin-community/web-kit) 与 [`lin-community/grove`](https://github.com/lin-community/grove) 之上，V1 前端采用 **Vue 3 + TypeScript + Vite + Element Plus** 并遵循 **Lin Cyan Editorial** 现代极简视觉规范。

> **零 JVM · 生产环境零 Node.js · 毫秒级冷启动 · 内存占用 < 30 MB · 单原生二进制交付**

[English](README.md)

---

## 系统架构

```text
┌──────────────────────────────────────────────────────────────────────────┐
│  浏览器 / 兼容原版 RuoYi-Vue v3.9.2 前端                                  │
│  • V1 主控制台：Vue 3 + TypeScript + Vite + Element Plus                  │
│    （Lin Cyan Editorial 主题，亮/暗模式持久化于 localStorage['lin-doc-theme']）│
│  • 开发模式：Vite 代理 /dev-api -> http://127.0.0.1:8080（秒级 HMR）      │
│  • 生产模式：grove.web StaticSpa 同源托管 frontend/dist/，零 Node/Nginx   │
└────────────────────────────────────┬─────────────────────────────────────┘
                                     │ REST (ErrorEnvelopeStyle.RuoYi)
                                     ▼
┌──────────────────────────────────────────────────────────────────────────┐
│  ruoyi-lin 后端（100% 纯 Lin 单二进制服务）                               │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │  web-kit 应用框架底座（Fail-Closed 启动安全自检）                   │  │
│  │  • Deny-by-Default 路由表守卫（RequireAuth / RequirePerm）          │  │
│  │  • 5 级全参数化 DataScope 与 ValidateOrderBy 排序列白名单           │  │
│  │  • 严格 JSON Schema（additionalProperties: false 防 Mass Assignment）│ │
│  │  • 双轨 ID：CSPRNG-UUIDv7（审计/上传）+ SecureToken256（会话/jti）  │  │
│  │  • 双维度限流 + 脱敏操作日志（OperLog）+ 防重提交（RepeatSubmit）    │  │
│  └────────────────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────┐  ┌──────────────────────────────────────┐  │
│  │  14 个核心业务模块        │  │  安全加固与运维能力                   │  │
│  │  • 系统管理（8）：用户、  │  │  • Argon2id + BCrypt ($2a$/$2b$)     │  │
│  │    部门、岗位、菜单、角色、│  │    双前缀识别，登录成功透明升级       │  │
│  │    字典、参数、通知公告   │  │  • JWT jti 吊销表（在线强退即时生效） │  │
│  │  • 系统监控（6）：操作日志、│  │  • 登录防爆破锁定（5 次失败锁 10 分钟）│  │
│  │    登录日志、在线用户、   │  │  • cron 显式白名单任务（彻底消除 RCE）│  │
│  │    定时任务、服务监控、   │  │  • 上传 Magic-Byte 文件头强校验       │  │
│  │    缓存监控               │  │  • 纯 Lin XLSX 导出 & OpenAPI 3.1    │  │
│  └──────────────────────────┘  └──────────────────────────────────────┘  │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │  可插拔存储与缓存适配层（`db` + `orm`）                             │  │
│  │  • 存储：MemoryStore（默认开箱）| KvStore | SqlStore (mysql/pg)    │  │
│  │  • 缓存：MemoryCache（默认开箱）| RedisCache（纯 Lin redis）        │  │
│  └────────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────┘
```

### 跨目标共享内核（`shared-wasm/`）

- 零依赖纯 Lin 共享内核，提供 **GM/T 0004-2012 国密 SM3** 摘要（`DigestPayloadSm3` / `VerifyPayloadSm3`）与零浮点漂移的**精确十进制金额校验**（`ValidateAmount` / `NormalizeAmount`）。
- 支持原生测试以及 `--target js-none` / `--target wasm32-wasi` 编译目标。
- 前端消费端类型声明与包装层位于 `frontend/src/shared/`（`shared-wasm.d.ts` + `index.ts`），严格对齐 [`lin-community/vite-plugin-lin`](https://github.com/lin-community/vite-plugin-lin) 契约，并内置纯 TS 回退实现以保证 Node CI 零未发布依赖构建通过。

---

## 安全特性对比（对比原版 Java RuoYi）

| 维度 | 原版 Java RuoYi | RuoYi-Lin |
| :--- | :--- | :--- |
| **路由鉴权模型** | 注解式声明（新增接口漏加易导致越权） | **`web-kit` Deny-by-Default Fail-Closed**：未显式声明公开/鉴权策略的路由在启动自检直接报错阻断 |
| **定时任务（`sys_job`）** | Quartz 反射调用任意 Bean 方法（历史高危 RCE 面） | **显式白名单注册表**（`Map[String, JobFn]`）：零反射，未知目标一律拒绝 |
| **密码存储与迁移** | 单一 BCrypt | 默认 **`Argon2id`**，同时兼容 `$2a$`/`$2b$` 旧密文并在首次成功登录时透明升级 |
| **SQL 与数据权限** | 拼接 `dataScope` SQL 片段与 `orderByColumn` | **100% `sql-builder` 参数化绑定** + 参数化 5 级 `DataScope` + `ValidateOrderBy` 白名单 |
| **请求体反序列化** | POJO 自动绑定（存在 Mass Assignment 风险） | 预编译 `json-schema` 强制 **`additionalProperties: false`** 拒绝非法多余字段 |
| **会话吊销** | 依赖外部状态同步 | JWT `jti`（`SecureToken256`）实时接入吊销表，`/monitor/online/forceLogout` 立即失效 |
| **文件上传安全** | 主要依赖后缀名判断 | **Magic-Byte 文件头检测**（`DetectUploadMagic`）+ `SafeUploadFilename` + 大小上限 |
| **生产部署形态** | JVM（约 300~600 MB 内存）+ Node/Nginx | **单个原生二进制**（内存 < 30 MB），`grove.web` `StaticSpa` 直接托管静态包，零 Node |

---

## 已实现模块（14/18 项）

- **认证与会话**：`POST /login`、`POST /logout`、`GET /getInfo`、`GET /getRouters`、`GET /captchaImage`
- **系统管理（8 项）**：用户管理（含纯 Lin `xlsx` 导出）、部门管理（树形 + 排除节点）、岗位管理、菜单管理（目录/菜单/按钮权限）、角色管理（菜单树 + 5 级 `DataScope`）、字典管理（类型 + 数据）、参数配置、通知公告
- **系统监控（6 项）**：操作日志、登录日志（含账号解锁）、在线用户（JWT `jti` 强退）、定时任务（显式白名单 + 执行一次）、服务监控（Lin 运行时/内存/QPS/主机指标）、缓存监控（命中率/命名空间/键值检视与清理）
- **公共与接口文档**：`POST /common/upload`、`GET /common/download`、`GET /openapi.json`、`GET /docs`（OpenAPI 3.1 + Lin 蓝青 Swagger UI）
- **明确裁剪（4 项非目标）**：Velocity 代码生成、拖拽表单构建器、Druid 监控页、原版 Springfox Swagger 2。

---

## 演示账号

默认 `MemoryStore` 开箱预置以下演示账号：

| 用户名 | 密码 | 角色 | 说明 |
| :--- | :--- | :--- | :--- |
| `admin` | `admin123` | 超级管理员（`*:*:*`） | 使用 `$argon2id$` 哈希存储 |
| `legacy` | `legacy123` | 普通用户 | 预置旧版 BCrypt `$2b$` 哈希，首次登录成功即透明升级为 `$argon2id$` |

---

## 快速开始

### 1. 开箱即用（`MemoryStore`，零外部数据库依赖）

需要 **Lin `>= 0.20.2`** 与 **Node.js `>= 22`**（仅前端构建期需要，生产运行无需 Node）。

```bash
# 1) 构建前端静态产物
cd frontend
npm ci
npm run build
cd ..

# 2) 启动纯 Lin 后端（单进程同时提供 REST API 与 frontend/dist/ 静态托管）
cd backend
lin fetch .
lin run .
```

浏览器访问 `http://127.0.0.1:8080`，使用 `admin` / `admin123` 登录。

### 2. 本地开发模式（Vite HMR + Lin 后端）

在两个终端中分别启动后端与 Vite 开发服务器。Vite 自动将 `/dev-api/*` 代理至 `http://127.0.0.1:8080`（自动剥离 `/dev-api` 前缀）：

```bash
# 终端 1 — 启动 Lin 后端（:8080）
cd backend
lin run .

# 终端 2 — 启动 Vite 前端开发服务器（:5173）
cd frontend
npm install
npm run dev
```

浏览器访问 `http://127.0.0.1:5173`。

### 3. Docker Compose 一键拉起依赖（MySQL 8 + Redis + 可选 PostgreSQL 16）

```bash
# 默认栈：MySQL 8.0（自动挂载 sql/ry_mysql.sql 初始化）+ Redis 7
docker compose up -d

# 如需同时启动 PostgreSQL 16（自动挂载 sql/ry_postgres.sql 初始化）
docker compose --profile postgres up -d
```

### 4. 生产单二进制部署（`db`/`orm` MySQL 或 PostgreSQL + Redis）

1. 导入生产数据库表结构（MySQL 8 使用 `sql/ry_mysql.sql`，PostgreSQL 16 使用 `sql/ry_postgres.sql`）：
   ```bash
   # MySQL 8
   mysql -u root -p ruoyi < sql/ry_mysql.sql
   # 或 PostgreSQL 16
   psql -U ruoyi -d ruoyi -f sql/ry_postgres.sql
   ```
2. 构建前端静态包（`frontend/dist/`，已通过 Vite `manualChunks` 拆分 `element-plus`，全部 chunk 均低于 500 kB）并编译后端原生二进制：
   ```bash
   cd frontend && npm ci && npm run build && cd ..
   cd backend && lin build . -o ../ruoyi-lin-server && cd ..
   ```
3. 配置生产环境变量启动（`.Prod` 模式下 `web-kit` 强制校验强 `JWT_SECRET`、禁止通配 CORS 等安全红线）：
   ```bash
   export RUOYI_ENV=prod
   # MySQL 模式：
   export RUOYI_STORE=mysql
   export RUOYI_MYSQL_DSN="user:password@tcp(127.0.0.1:3306)/ruoyi?tls=preferred"
   # 或 PostgreSQL 模式：
   # export RUOYI_STORE=postgres
   # export RUOYI_POSTGRES_URL="postgres://user:password@127.0.0.1:5432/ruoyi?sslmode=require"
   export RUOYI_CACHE=redis
   export RUOYI_REDIS_ADDR="127.0.0.1:6379"
   export RUOYI_JWT_SECRET="<至少32字节高熵随机密钥>"
   export RUOYI_STATIC_DIR="./frontend/dist"
   # 可选：从 "LKRG" 加密密钥库加载 JWT_SECRET / MYSQL_DSN / POSTGRES_URL / REDIS_PASSWORD
   # （读取后立即 Lock() 清零内存密钥；未设置时保持原有环境变量 Fail-Closed 行为）
   # export RUOYI_KEYRING_PATH="/etc/ruoyi-lin/secrets.lkrg"
   # export RUOYI_KEYRING_PASS="<主口令>"
   ./ruoyi-lin-server
   ```
   全部 14 个模块统一经由 `RuoyiStore` → `SqlStore` 执行 CRUD，底层复用 [`lin-community/db`](https://github.com/lin-community/db) 与 [`lin-community/orm`](https://github.com/lin-community/orm)（`QueryWrapper`、`PageRequest`、`ParseSqlQueries` / `CompileSqlQuery`，零原始 SQL 字符串拼接）。
   `grove.web` `StaticSpa` 直接托管 `frontend/dist/`（内置 SPA History 回退、`index.html` 输出 `no-cache`、带 hash 静态资源长缓存），**生产环境零 Node、零 Nginx**。

---

## 视觉规范（`Lin Cyan Editorial`）

- 彻底告别 2018 老土蓝后台皮肤，采用现代极简 SaaS 蓝青主色（`#0EA5E9` → `#06B6D4`）、`10px` 柔和卡片、`tabular-nums` 等宽指标数字与可折叠清爽侧边栏。
- 一键切换**亮色（`EditorialLight`）/ 暗色（`MidnightDark`）**模式，偏好自动持久化于 **`localStorage['lin-doc-theme']`**。
- 仪表盘首页实时展示主机、CPU、内存、进程 RSS/线程数、运行时长、QPS 与缓存命中率（`GET /monitor/server` 已接入 [`lin-community/sysinfo`](https://github.com/lin-community/sysinfo)，Linux 读取真实 `/proc/*`，macOS/Windows 零子进程结构化降级为 `0`）。
- 后端接口严格遵循 `ErrorEnvelopeStyle.RuoYi`，可零改动直连原版 RuoYi-Vue v3.9.2（Vue 2）前端。

---

## 本地测试与质量门禁

```bash
# 后端全量质量检查（纯 Lin，无 FFI，支持 Linux + Windows 双平台 CI）
cd backend
lin fmt --check .
lin check --deny-warnings .
lin test --no-cache -v .
lin test --no-cache --race -v .

# 跨目标共享内核（纯 Lin SM3 + 十进制金额校验）
cd shared-wasm
lin fmt --check .
lin check --deny-warnings .
lin test --no-cache -v .

# 前端严格 TypeScript 检查与生产打包
cd frontend
npm ci
npm run build
```

---

## 已知限制（Known Limitations）

- **默认 `MemoryStore` 为内存态**：进程重启后数据重置；需持久化请切换 `KvStore`、`RUOYI_STORE=mysql`（`sql/ry_mysql.sql`）或 `RUOYI_STORE=postgres`（`sql/ry_postgres.sql`）。
- **`SqlStore` 离线测试使用 `db.MockDriver`**：真实 MySQL 8 与 PostgreSQL 16 联调可通过仓库根目录 `docker-compose.yml` 一键拉起，GitHub Actions CI 保持零外部数据库依赖。
- **`vite-plugin-lin` 接入方式**：因 `lin-community/vite-plugin-lin` 尚未发布至 npm，`frontend/package.json` 不写入本地 `file:` 依赖以防破坏远端 CI，仅在 `frontend/src/shared/` 中提供类型契约与回退包装。
- **SQLite 为可选适配器**：为确保 GitHub Actions 双平台 CI（`ubuntu-latest` + `windows-latest`）保持 100% 纯 Lin 且无 `sqlite3.dll` 依赖，默认 `backend/lin.toml` 不引入 FFI 包 `lin-community/sqlite`；如需本地 SQLite 部署可参考 `sql/ry_sqlite.sql`。
- **不包含动态代码生成与反射调度**：出于安全边界考虑，Velocity 代码生成、在线表单拖拽与 Quartz 反射调用均不纳入；新增定时任务需在后端白名单表中显式注册。
- **V1 前端采用 Vue 3 + Vite**：V1 务实采用 TypeScript/Vue 3 + Element Plus 提供完整后台体验并编译为静态包由单二进制托管；纯 Lin `loom` 前端（`frontend-loom/`）留待 V2 独立演进。

---

## 开源协议

本项目基于 [Apache License 2.0](LICENSE) 开源。
