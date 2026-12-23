-- RuoYi-Lin PostgreSQL 16 Schema (compatible with RuoYi-Vue v3.9.2)
-- Encoding: UTF-8

-- 1. Department table
CREATE TABLE IF NOT EXISTS sys_dept (
  dept_id     BIGSERIAL PRIMARY KEY,
  parent_id   BIGINT      DEFAULT 0,
  ancestors   VARCHAR(50) DEFAULT '',
  dept_name   VARCHAR(30) DEFAULT '',
  order_num   INTEGER     DEFAULT 0,
  leader      VARCHAR(20) DEFAULT NULL,
  phone       VARCHAR(11) DEFAULT NULL,
  email       VARCHAR(50) DEFAULT NULL,
  status      CHAR(1)     DEFAULT '0',
  del_flag    CHAR(1)     DEFAULT '0',
  create_by   VARCHAR(64) DEFAULT '',
  create_time TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
  update_by   VARCHAR(64) DEFAULT '',
  update_time TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
);

-- 2. User table
CREATE TABLE IF NOT EXISTS sys_user (
  user_id     BIGSERIAL PRIMARY KEY,
  dept_id     BIGINT       DEFAULT NULL,
  user_name   VARCHAR(30)  NOT NULL UNIQUE,
  nick_name   VARCHAR(30)  NOT NULL,
  user_type   VARCHAR(2)   DEFAULT '00',
  email       VARCHAR(50)  DEFAULT '',
  phonenumber VARCHAR(11)  DEFAULT '',
  sex         CHAR(1)      DEFAULT '0',
  avatar      VARCHAR(100) DEFAULT '',
  password    VARCHAR(255) DEFAULT '',
  status      CHAR(1)      DEFAULT '0',
  del_flag    CHAR(1)      DEFAULT '0',
  login_ip    VARCHAR(128) DEFAULT '',
  login_date  TIMESTAMP    DEFAULT NULL,
  create_by   VARCHAR(64)  DEFAULT '',
  create_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by   VARCHAR(64)  DEFAULT '',
  update_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark      VARCHAR(500) DEFAULT NULL
);

-- 3. Post table
CREATE TABLE IF NOT EXISTS sys_post (
  post_id     BIGSERIAL PRIMARY KEY,
  post_code   VARCHAR(64)  NOT NULL,
  post_name   VARCHAR(50)  NOT NULL,
  post_sort   INTEGER      NOT NULL DEFAULT 0,
  status      CHAR(1)      NOT NULL DEFAULT '0',
  create_by   VARCHAR(64)  DEFAULT '',
  create_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by   VARCHAR(64)  DEFAULT '',
  update_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark      VARCHAR(500) DEFAULT NULL
);

-- 4. Role table
CREATE TABLE IF NOT EXISTS sys_role (
  role_id             BIGSERIAL PRIMARY KEY,
  role_name           VARCHAR(30)  NOT NULL,
  role_key            VARCHAR(100) NOT NULL,
  role_sort           INTEGER      NOT NULL DEFAULT 0,
  data_scope          CHAR(1)      DEFAULT '1',
  menu_check_strictly BOOLEAN      DEFAULT TRUE,
  dept_check_strictly BOOLEAN      DEFAULT TRUE,
  status              CHAR(1)      NOT NULL DEFAULT '0',
  del_flag            CHAR(1)      DEFAULT '0',
  create_by           VARCHAR(64)  DEFAULT '',
  create_time         TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by           VARCHAR(64)  DEFAULT '',
  update_time         TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark              VARCHAR(500) DEFAULT NULL
);

-- 5. Menu table
CREATE TABLE IF NOT EXISTS sys_menu (
  menu_id     BIGSERIAL PRIMARY KEY,
  menu_name   VARCHAR(50)  NOT NULL,
  parent_id   BIGINT       DEFAULT 0,
  order_num   INTEGER      DEFAULT 0,
  path        VARCHAR(200) DEFAULT '',
  component   VARCHAR(255) DEFAULT NULL,
  query       VARCHAR(255) DEFAULT NULL,
  route_name  VARCHAR(50)  DEFAULT '',
  is_frame    VARCHAR(4)   DEFAULT '1',
  is_cache    VARCHAR(4)   DEFAULT '0',
  menu_type   CHAR(1)      DEFAULT '',
  visible     CHAR(1)      DEFAULT '0',
  status      CHAR(1)      DEFAULT '0',
  perms       VARCHAR(100) DEFAULT NULL,
  icon        VARCHAR(100) DEFAULT '#',
  create_by   VARCHAR(64)  DEFAULT '',
  create_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by   VARCHAR(64)  DEFAULT '',
  update_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark      VARCHAR(500) DEFAULT ''
);

-- 6. User-Role relation
CREATE TABLE IF NOT EXISTS sys_user_role (
  user_id BIGINT NOT NULL,
  role_id BIGINT NOT NULL,
  PRIMARY KEY (user_id, role_id)
);

-- 7. Role-Menu relation
CREATE TABLE IF NOT EXISTS sys_role_menu (
  role_id BIGINT NOT NULL,
  menu_id BIGINT NOT NULL,
  PRIMARY KEY (role_id, menu_id)
);

-- 8. Role-Dept relation (Custom DataScope = 2)
CREATE TABLE IF NOT EXISTS sys_role_dept (
  role_id BIGINT NOT NULL,
  dept_id BIGINT NOT NULL,
  PRIMARY KEY (role_id, dept_id)
);

-- 9. User-Post relation
CREATE TABLE IF NOT EXISTS sys_user_post (
  user_id BIGINT NOT NULL,
  post_id BIGINT NOT NULL,
  PRIMARY KEY (user_id, post_id)
);

-- 10. Operation log (UUIDv7 trace_id alongside BIGSERIAL oper_id)
CREATE TABLE IF NOT EXISTS sys_oper_log (
  oper_id        BIGSERIAL PRIMARY KEY,
  trace_id       CHAR(36)      DEFAULT '',
  title          VARCHAR(50)   DEFAULT '',
  business_type  INTEGER       DEFAULT 0,
  method         VARCHAR(200)  DEFAULT '',
  request_method VARCHAR(10)   DEFAULT '',
  operator_type  INTEGER       DEFAULT 0,
  oper_name      VARCHAR(50)   DEFAULT '',
  dept_name      VARCHAR(50)   DEFAULT '',
  oper_url       VARCHAR(255)  DEFAULT '',
  oper_ip        VARCHAR(128)  DEFAULT '',
  oper_location  VARCHAR(255)  DEFAULT '',
  oper_param     VARCHAR(2000) DEFAULT '',
  json_result    VARCHAR(2000) DEFAULT '',
  status         INTEGER       DEFAULT 0,
  error_msg      VARCHAR(2000) DEFAULT '',
  oper_time      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
  cost_time      BIGINT        DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_sys_oper_log_time ON sys_oper_log (oper_time);

-- 11. Dict type table
CREATE TABLE IF NOT EXISTS sys_dict_type (
  dict_id     BIGSERIAL PRIMARY KEY,
  dict_name   VARCHAR(100) DEFAULT '',
  dict_type   VARCHAR(100) DEFAULT '' UNIQUE,
  status      CHAR(1)      DEFAULT '0',
  create_by   VARCHAR(64)  DEFAULT '',
  create_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by   VARCHAR(64)  DEFAULT '',
  update_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark      VARCHAR(500) DEFAULT NULL
);

-- 12. Dict data table
CREATE TABLE IF NOT EXISTS sys_dict_data (
  dict_code   BIGSERIAL PRIMARY KEY,
  dict_sort   INTEGER      DEFAULT 0,
  dict_label  VARCHAR(100) DEFAULT '',
  dict_value  VARCHAR(100) DEFAULT '',
  dict_type   VARCHAR(100) DEFAULT '',
  css_class   VARCHAR(100) DEFAULT NULL,
  list_class  VARCHAR(100) DEFAULT NULL,
  is_default  CHAR(1)      DEFAULT 'N',
  status      CHAR(1)      DEFAULT '0',
  create_by   VARCHAR(64)  DEFAULT '',
  create_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by   VARCHAR(64)  DEFAULT '',
  update_time TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark      VARCHAR(500) DEFAULT NULL
);

-- 13. Parameter config table
CREATE TABLE IF NOT EXISTS sys_config (
  config_id    BIGSERIAL PRIMARY KEY,
  config_name  VARCHAR(100) DEFAULT '',
  config_key   VARCHAR(100) DEFAULT '' UNIQUE,
  config_value VARCHAR(500) DEFAULT '',
  config_type  CHAR(1)      DEFAULT 'N',
  create_by    VARCHAR(64)  DEFAULT '',
  create_time  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by    VARCHAR(64)  DEFAULT '',
  update_time  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark       VARCHAR(500) DEFAULT NULL
);

-- 14. Login audit log table
CREATE TABLE IF NOT EXISTS sys_logininfor (
  info_id        BIGSERIAL PRIMARY KEY,
  trace_id       CHAR(36)     DEFAULT '',
  user_name      VARCHAR(50)  DEFAULT '',
  ipaddr         VARCHAR(128) DEFAULT '',
  login_location VARCHAR(255) DEFAULT '',
  browser        VARCHAR(50)  DEFAULT '',
  os             VARCHAR(50)  DEFAULT '',
  status         CHAR(1)      DEFAULT '0',
  msg            VARCHAR(255) DEFAULT '',
  login_time     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_sys_logininfor_time ON sys_logininfor (login_time);

-- 15. Scheduled job table (whitelist target only, ZERO reflection/eval)
CREATE TABLE IF NOT EXISTS sys_job (
  job_id          BIGSERIAL PRIMARY KEY,
  job_name        VARCHAR(64)  DEFAULT '',
  job_group       VARCHAR(64)  DEFAULT 'DEFAULT',
  invoke_target   VARCHAR(128) NOT NULL,
  cron_expression VARCHAR(255) DEFAULT '',
  misfire_policy  VARCHAR(20)  DEFAULT '3',
  concurrent      CHAR(1)      DEFAULT '1',
  status          CHAR(1)      DEFAULT '0',
  create_by       VARCHAR(64)  DEFAULT '',
  create_time     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  update_by       VARCHAR(64)  DEFAULT '',
  update_time     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  remark          VARCHAR(500) DEFAULT ''
);

-- 16. Scheduled job execution log
CREATE TABLE IF NOT EXISTS sys_job_log (
  job_log_id     BIGSERIAL PRIMARY KEY,
  run_id         VARCHAR(36)   DEFAULT '',
  job_name       VARCHAR(64)   NOT NULL,
  job_group      VARCHAR(64)   NOT NULL,
  invoke_target  VARCHAR(128)  NOT NULL,
  job_message    VARCHAR(500)  DEFAULT '',
  status         CHAR(1)       DEFAULT '0',
  exception_info VARCHAR(2000) DEFAULT '',
  create_time    TIMESTAMP     DEFAULT CURRENT_TIMESTAMP
);

-- 17. Notice / announcement table
CREATE TABLE IF NOT EXISTS sys_notice (
  notice_id      BIGSERIAL PRIMARY KEY,
  notice_title   VARCHAR(50) NOT NULL,
  notice_type    CHAR(1)     NOT NULL,
  notice_content TEXT        DEFAULT NULL,
  status         CHAR(1)     DEFAULT '0',
  create_by      VARCHAR(64) DEFAULT '',
  create_time    TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
  update_by      VARCHAR(64) DEFAULT '',
  update_time    TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
  remark         VARCHAR(255) DEFAULT NULL
);

-- Baseline seed data (idempotent)
INSERT INTO sys_dept (dept_id, parent_id, ancestors, dept_name, order_num, leader, phone, email, status) VALUES
(100, 0,   '0',         'RuoYi-Lin Tech',  0, 'Lin Admin', '15888888888', 'admin@ruoyi-lin.dev', '0'),
(101, 100, '0,100',     'HQ Engineering',  1, 'Alice',     '15888888881', 'hq@ruoyi-lin.dev',    '0'),
(102, 100, '0,100',     'Cloud Branch',    2, 'Bob',       '15888888882', 'cloud@ruoyi-lin.dev', '0'),
(103, 101, '0,100,101', 'R&D Platform',    1, 'Carol',     '15888888883', 'rd@ruoyi-lin.dev',    '0'),
(104, 101, '0,100,101', 'Security Ops',    2, 'Dave',      '15888888884', 'sec@ruoyi-lin.dev',   '0')
ON CONFLICT (dept_id) DO NOTHING;

INSERT INTO sys_role (role_id, role_name, role_key, role_sort, data_scope, status, remark) VALUES
(1, 'Super Admin',   'admin',   1, '1', '0', 'Full system administrator'),
(2, 'Dept Manager',  'manager', 2, '4', '0', 'Department and sub-departments'),
(3, 'Common User',   'common',  3, '5', '0', 'Self-only data scope')
ON CONFLICT (role_id) DO NOTHING;

INSERT INTO sys_post (post_id, post_code, post_name, post_sort, status) VALUES
(1, 'ceo',  'Chief Executive',    1, '0'),
(2, 'se',   'Principal Engineer', 2, '0'),
(3, 'hr',   'People Ops',         3, '0'),
(4, 'user', 'Staff Member',       4, '0')
ON CONFLICT (post_id) DO NOTHING;

INSERT INTO sys_config (config_id, config_name, config_key, config_value, config_type, remark) VALUES
(1, 'Captcha Enabled', 'sys.account.captchaEnabled', 'true',        'Y', 'Enable image captcha on login'),
(2, 'UI Theme',        'sys.index.skinName',         'lin-cyan',    'Y', 'Modern Lin Cyan Editorial theme'),
(3, 'Side Theme',      'sys.index.sideTheme',        'theme-light', 'Y', 'Sidebar theme')
ON CONFLICT (config_id) DO NOTHING;

INSERT INTO sys_job (job_id, job_name, job_group, invoke_target, cron_expression, misfire_policy, concurrent, status, remark) VALUES
(1, 'Cache Sweeper',    'SYSTEM',  'ryCleanExpiredCache', '0 */10 * * *', '3', '1', '0', 'Purge expired cache entries'),
(2, 'System Heartbeat', 'DEFAULT', 'ryHeartbeat',         '*/5 * * * *',  '3', '1', '0', 'Emit runtime heartbeat')
ON CONFLICT (job_id) DO NOTHING;

-- Advance sequences past seeded primary keys
SELECT setval('sys_dept_dept_id_seq',      GREATEST(200, (SELECT COALESCE(MAX(dept_id), 200) FROM sys_dept)));
SELECT setval('sys_user_user_id_seq',      GREATEST(100, (SELECT COALESCE(MAX(user_id), 100) FROM sys_user)));
SELECT setval('sys_post_post_id_seq',      GREATEST(20,  (SELECT COALESCE(MAX(post_id), 20)  FROM sys_post)));
SELECT setval('sys_role_role_id_seq',      GREATEST(100, (SELECT COALESCE(MAX(role_id), 100) FROM sys_role)));
SELECT setval('sys_menu_menu_id_seq',      GREATEST(2000,(SELECT COALESCE(MAX(menu_id), 2000) FROM sys_menu)));
SELECT setval('sys_dict_type_dict_id_seq', GREATEST(100, (SELECT COALESCE(MAX(dict_id), 100) FROM sys_dict_type)));
SELECT setval('sys_dict_data_dict_code_seq', GREATEST(100, (SELECT COALESCE(MAX(dict_code), 100) FROM sys_dict_data)));
SELECT setval('sys_config_config_id_seq',  GREATEST(100, (SELECT COALESCE(MAX(config_id), 100) FROM sys_config)));
SELECT setval('sys_notice_notice_id_seq',  GREATEST(100, (SELECT COALESCE(MAX(notice_id), 100) FROM sys_notice)));
SELECT setval('sys_oper_log_oper_id_seq',  GREATEST(100, (SELECT COALESCE(MAX(oper_id), 100) FROM sys_oper_log)));
SELECT setval('sys_logininfor_info_id_seq', GREATEST(100, (SELECT COALESCE(MAX(info_id), 100) FROM sys_logininfor)));
SELECT setval('sys_job_job_id_seq',        GREATEST(100, (SELECT COALESCE(MAX(job_id), 100) FROM sys_job)));
SELECT setval('sys_job_log_job_log_id_seq', GREATEST(100, (SELECT COALESCE(MAX(job_log_id), 100) FROM sys_job_log)));
