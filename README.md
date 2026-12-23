# RuoYi-Lin

A single-binary, pure-Lin enterprise RBAC administration platform **100% REST-contract compatible with RuoYi-Vue v3.9.2**, built on [`lin-community/web-kit`](https://github.com/lin-community/web-kit) and [`lin-community/grove`](https://github.com/lin-community/grove), paired with a modern **Vue 3 + TypeScript + Vite + Element Plus** console styled with **Lin Cyan Editorial**.

> **Zero JVM. Zero Node.js in production. Millisecond cold start. Memory footprint < 30 MB.**

[简体中文](README.zh-CN.md)

---

## Architecture

```text
┌──────────────────────────────────────────────────────────────────────────┐
│  Browser / Legacy RuoYi-Vue v3.9.2 Client                                │
│  • V1 Console: Vue 3 + TypeScript + Vite + Element Plus                  │
│    (Lin Cyan Editorial theme, light/dark via localStorage['lin-doc-theme']) │
│  • Dev:  Vite dev server proxies /dev-api -> http://127.0.0.1:8080       │
│  • Prod: Same-origin static bundle (frontend/dist/) served by grove.web  │
└────────────────────────────────────┬─────────────────────────────────────┘
                                     │ REST (ErrorEnvelopeStyle.RuoYi)
                                     ▼
┌──────────────────────────────────────────────────────────────────────────┐
│  ruoyi-lin Backend (Single Native Pure-Lin Binary)                       │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │  web-kit App Core (Fail-Closed Startup Self-Check)                 │  │
│  │  • Deny-by-Default Route Registry (RequireAuth / RequirePerm)      │  │
│  │  • 5-Level Parameterized DataScope & ValidateOrderBy Whitelist     │  │
│  │  • Strict JSON Schema (additionalProperties: false)                │  │
│  │  • Dual-Track IDs: CSPRNG-UUIDv7 (Audit/Upload) + SecureToken256   │  │
│  │  • Dual-Dimension Rate Limiter + Redacted OperLog + RepeatSubmit   │  │
│  └────────────────────────────────────────────────────────────────────┘  │
│  ┌──────────────────────────┐  ┌──────────────────────────────────────┐  │
│  │  14 RuoYi-Vue Modules    │  │  Security & Operations               │  │
│  │  • System (8): User,     │  │  • Argon2id + BCrypt ($2a$/$2b$)     │  │
│  │    Dept, Post, Menu,     │  │    transparent upgrade on login      │  │
│  │    Role, Dict, Config,   │  │  • JWT jti revocation (forceLogout)  │  │
│  │    Notice                │  │  • Login brute-force lockout (5/10m) │  │
│  │  • Monitor (6): OperLog, │  │  • Explicit cron whitelist (no RCE)  │  │
│  │    LoginInfor, Online,   │  │  • Magic-Byte upload validation      │  │
│  │    Job, Server, Cache    │  │  • Pure-Lin XLSX export & OpenAPI 3.1│  │
│  └──────────────────────────┘  └──────────────────────────────────────┘  │
│  ┌────────────────────────────────────────────────────────────────────┐  │
│  │  Pluggable Storage & Cache Adapters (`db` + `orm`)                 │  │
│  │  • Store: MemoryStore (default) | KvStore | SqlStore (mysql/pg)    │  │
│  │  • Cache: MemoryCache (default) | RedisCache (pure-Lin redis)      │  │
│  └────────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────┘
```

### Shared Cross-Target Kernel (`shared-wasm/`)

- Pure-Lin, zero-dependency kernel providing **GM/T 0004-2012 SM3** digest (`DigestPayloadSm3` / `VerifyPayloadSm3`) and exact fixed-point **decimal amount validation** (`ValidateAmount` / `NormalizeAmount`, zero float rounding drift).
- Verified across native tests as well as `--target js-none` and `--target wasm32-wasi`.
- Browser TypeScript declarations and consumer wrapper live in `frontend/src/shared/` (`shared-wasm.d.ts` + `index.ts`), matching the [`lin-community/vite-plugin-lin`](https://github.com/lin-community/vite-plugin-lin) contract with a zero-dependency TS fallback so CI builds cleanly without unpublished npm packages.

---

## Security Highlights vs. Legacy Java RuoYi

| Area | Legacy Java RuoYi | RuoYi-Lin |
| :--- | :--- | :--- |
| **Route Authorization** | Annotation-based (easy to forget on new endpoints) | **Deny-by-Default Fail-Closed** via `web-kit`: any route without explicit public/auth policy aborts startup |
| **Scheduled Tasks (`sys_job`)** | Quartz reflection invokes arbitrary Java beans (historical RCE vector) | **Explicit Whitelist Registry** (`Map[String, JobFn]`): zero reflection, unknown targets rejected |
| **Password Hashing** | BCrypt only | **Argon2id** by default + dual-prefix verifier transparently upgrading `$2a$`/`$2b$` hashes on login |
| **SQL & DataScope** | String-concatenated `dataScope` SQL fragments & `orderByColumn` | **100% parameterized `sql-builder`** + parameterized 5-level `DataScope` + `ValidateOrderBy` whitelist |
| **Payload Binding** | Spring POJO binding (Mass Assignment risk) | Compiled `json-schema` with **`additionalProperties: false`** rejects unexpected fields |
| **Session Revocation** | Stateless or external store | JWT `jti` (`SecureToken256`) tracked in revocation table; `/monitor/online/forceLogout` revokes immediately |
| **File Uploads** | Extension-based check | **Magic-Byte header inspection** (`DetectUploadMagic`) + `SafeUploadFilename` + size cap |
| **Deployment Runtime** | JVM (~300–600 MB RAM) + Node/Nginx | **Single native binary** (< 30 MB RAM), `grove.web` `StaticSpa` serves `frontend/dist/` directly |

---

## Implemented Scope (14 Modules)

- **Auth**: `POST /login`, `POST /logout`, `GET /getInfo`, `GET /getRouters`, `GET /captchaImage`
- **System (8)**: Users (with pure-Lin `xlsx` export), Departments (tree + exclude), Posts, Menus (routes & button perms), Roles (menu tree + 5-level `DataScope`), Dictionaries (type + data), Parameters (Config), Notices
- **Monitor (6)**: Operation Logs, Login Audit (+ account unlock), Online Sessions (`forceLogout`), Scheduled Jobs (explicit whitelist + run once), Server Runtime Metrics, Cache Monitor & Inspector
- **Common & Docs**: `POST /common/upload`, `GET /common/download`, `GET /openapi.json`, `GET /docs` (OpenAPI 3.1 + Lin Cyan Swagger UI)
- **Explicit Non-Goals (4)**: Velocity code generator, drag-and-drop form builder, Druid SQL console, legacy Springfox Swagger 2.

---

## Demo Credentials

When running with the default pre-seeded `MemoryStore`:

| Username | Password | Role | Notes |
| :--- | :--- | :--- | :--- |
| `admin` | `admin123` | Super Admin (`*:*:*`) | Stored with `$argon2id$` hash |
| `legacy` | `legacy123` | Common User | Seeded with legacy BCrypt `$2b$` hash; transparently upgrades to `$argon2id$` upon first successful login |

---

## Quick Start

### 1. Out-of-the-Box (`MemoryStore`, Zero External Dependencies)

Requires **Lin `>= 0.20.2`** and **Node.js `>= 22`** (build-time only for the frontend).

```bash
# 1) Build the static frontend bundle once
cd frontend
npm ci
npm run build
cd ..

# 2) Run the pure-Lin backend (serves both API and frontend/dist/ on :8080)
cd backend
lin fetch .
lin run .
```

Open `http://127.0.0.1:8080` and sign in with `admin` / `admin123`.

### 2. Local Development Mode (Vite HMR + Lin Backend)

Run the Lin backend and Vite dev server in two terminals. Vite automatically proxies `/dev-api/*` to `http://127.0.0.1:8080` (stripping the `/dev-api` prefix):

```bash
# Terminal 1 — Backend API (:8080)
cd backend
lin run .

# Terminal 2 — Frontend Dev Server (:5173)
cd frontend
npm install
npm run dev
```

Open `http://127.0.0.1:5173`.

### 3. Local Infrastructure via Docker Compose (MySQL 8 + Redis + Optional PostgreSQL 16)

```bash
# Default stack: MySQL 8.0 (initialized with sql/ry_mysql.sql) + Redis 7
docker compose up -d

# Include optional PostgreSQL 16 (initialized with sql/ry_postgres.sql)
docker compose --profile postgres up -d
```

### 4. Production Deployment (Single Binary + `db`/`orm` MySQL or PostgreSQL + Redis)

1. Initialize your database schema (`sql/ry_mysql.sql` for MySQL 8, or `sql/ry_postgres.sql` for PostgreSQL 16):
   ```bash
   # MySQL 8
   mysql -u root -p ruoyi < sql/ry_mysql.sql
   # OR PostgreSQL 16
   psql -U ruoyi -d ruoyi -f sql/ry_postgres.sql
   ```
2. Build the frontend static assets (`frontend/dist/`, with Vite `manualChunks` splitting `element-plus` below 500 kB per chunk) and compile the native backend binary:
   ```bash
   cd frontend && npm ci && npm run build && cd ..
   cd backend && lin build . -o ../ruoyi-lin-server && cd ..
   ```
3. Configure production environment variables (in `.Prod` mode, `web-kit` enforces a strong `JWT_SECRET`, non-wildcard CORS, and fail-closed security settings):
   ```bash
   export RUOYI_ENV=prod
   # MySQL mode:
   export RUOYI_STORE=mysql
   export RUOYI_MYSQL_DSN="user:password@tcp(127.0.0.1:3306)/ruoyi?tls=preferred"
   # OR PostgreSQL mode:
   # export RUOYI_STORE=postgres
   # export RUOYI_POSTGRES_URL="postgres://user:password@127.0.0.1:5432/ruoyi?sslmode=require"
   export RUOYI_CACHE=redis
   export RUOYI_REDIS_ADDR="127.0.0.1:6379"
   export RUOYI_JWT_SECRET="<at-least-32-random-bytes>"
   export RUOYI_STATIC_DIR="./frontend/dist"
   # Optional: load JWT_SECRET / MYSQL_DSN / POSTGRES_URL / REDIS_PASSWORD from an encrypted LKRG vault
   # (vault handle is locked/zeroized immediately after load; unset vars keep env Fail-Closed behavior)
   # export RUOYI_KEYRING_PATH="/etc/ruoyi-lin/secrets.lkrg"
   # export RUOYI_KEYRING_PASS="<master-passphrase>"
   ./ruoyi-lin-server
   ```
   All 14 modules route CRUD operations through `RuoyiStore` → `SqlStore`, powered by [`lin-community/db`](https://github.com/lin-community/db) and [`lin-community/orm`](https://github.com/lin-community/orm) (`QueryWrapper`, `PageRequest`, `ParseSqlQueries` / `CompileSqlQuery` with zero raw SQL string interpolation).
   `grove.web` `StaticSpa` serves `frontend/dist/` directly with SPA history fallback, `no-cache` on `index.html`, and long-lived immutable caching on hashed assets — **no Node.js or Nginx required in production**.

---

## UI & Theme (`Lin Cyan Editorial`)

- Replaces the legacy 2018 dark-blue RuoYi skin with a crisp SaaS aesthetic (`#0EA5E9` → `#06B6D4` primary accent, `10px` soft cards, `tabular-nums` metrics, collapsible sidebar).
- Built-in **Light / Dark mode toggle** persisted in `localStorage['lin-doc-theme']` (`EditorialLight` `#F8FAFC`/`#FFFFFF` and `MidnightDark` `#0B1220`/`#0F172A`).
- Dashboard home displays live host, CPU, memory, process RSS/threads, uptime, QPS, and cache hit rate from `GET /monitor/server` (backed by [`lin-community/sysinfo`](https://github.com/lin-community/sysinfo)) and `GET /monitor/cache`. On Linux `/proc/*` counters are populated directly; on macOS/Windows unavailable counters degrade cleanly to `0` with zero subprocesses.
- Because all endpoints follow `ErrorEnvelopeStyle.RuoYi`, the backend can also be connected directly to an unmodified upstream RuoYi-Vue v3.9.2 (Vue 2) frontend.

---

## Testing & Verification

```bash
# Backend quality gate (pure-Lin, zero FFI, 2-OS CI compatible)
cd backend
lin fmt --check .
lin check --deny-warnings .
lin test --no-cache -v .
lin test --no-cache --race -v .

# Shared cross-target kernel (pure-Lin SM3 + decimal validation)
cd shared-wasm
lin fmt --check .
lin check --deny-warnings .
lin test --no-cache -v .

# Frontend strict TypeScript check + production build
cd frontend
npm ci
npm run build
```

---

## Known Limitations

- **Default `MemoryStore` is ephemeral**: Data resets on restart unless switched to `KvStore`, `RUOYI_STORE=mysql` (`sql/ry_mysql.sql`), or `RUOYI_STORE=postgres` (`sql/ry_postgres.sql`).
- **`SqlStore` offline tests use `db.MockDriver`**: Live MySQL 8 and PostgreSQL 16 verification runs via `docker-compose.yml` rather than inside external-service-free GitHub Actions CI.
- **Vite plugin integration**: Because `lin-community/vite-plugin-lin` is not yet published on npm, `frontend/package.json` intentionally avoids unresolvable local `file:` dependencies and ships a clean TypeScript contract wrapper in `frontend/src/shared/`.
- **SQLite adapter is optional**: To keep 2-OS CI (`ubuntu-latest` + `windows-latest`) 100% pure-Lin with zero `sqlite3.dll` dependencies, `lin-community/sqlite` is intentionally omitted from default `backend/lin.toml`; `sql/ry_sqlite.sql` is provided for self-managed SQLite deployments.
- **No dynamic code generation / reflection**: By design, Velocity code generation, form builder, and Quartz reflection targets are excluded. New scheduled jobs must be registered explicitly in the backend whitelist map.
- **V1 Frontend uses Vue 3 + Vite**: The V1 console uses TypeScript/Vue 3 for full Element Plus ergonomics while compiling down to static files served by the single native Lin binary; a pure-Lin `loom` frontend (`frontend-loom/`) is planned for V2.

---

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
