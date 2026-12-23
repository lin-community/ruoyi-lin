-- RuoYi-Lin Optional SQLite Schema (for optional SqliteStore adapter)
-- NOTE: Default backend lin.toml is 100% pure-Lin (MemoryStore / KvStore / MysqlStore)
-- and intentionally excludes lin-community/sqlite (FFI) so 2-OS CI requires zero sqlite3.dll.
-- Users who install libsqlite3 locally may add lin-community/sqlite and initialize a local DB
-- with this schema matching sql/ry_mysql.sql.

PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;

CREATE TABLE IF NOT EXISTS sys_dept (
  dept_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  parent_id   INTEGER DEFAULT 0,
  ancestors   TEXT    DEFAULT '',
  dept_name   TEXT    DEFAULT '',
  order_num   INTEGER DEFAULT 0,
  leader      TEXT    DEFAULT '',
  phone       TEXT    DEFAULT '',
  email       TEXT    DEFAULT '',
  status      TEXT    DEFAULT '0',
  del_flag    TEXT    DEFAULT '0',
  create_by   TEXT    DEFAULT '',
  create_time TEXT    DEFAULT (datetime('now')),
  update_by   TEXT    DEFAULT '',
  update_time TEXT    DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS sys_user (
  user_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  dept_id     INTEGER,
  user_name   TEXT    NOT NULL UNIQUE,
  nick_name   TEXT    NOT NULL,
  user_type   TEXT    DEFAULT '00',
  email       TEXT    DEFAULT '',
  phonenumber TEXT    DEFAULT '',
  sex         TEXT    DEFAULT '0',
  avatar      TEXT    DEFAULT '',
  password    TEXT    DEFAULT '',
  status      TEXT    DEFAULT '0',
  del_flag    TEXT    DEFAULT '0',
  login_ip    TEXT    DEFAULT '',
  login_date  TEXT    DEFAULT '',
  create_by   TEXT    DEFAULT '',
  create_time TEXT    DEFAULT (datetime('now')),
  update_by   TEXT    DEFAULT '',
  update_time TEXT    DEFAULT (datetime('now')),
  remark      TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_post (
  post_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  post_code   TEXT    NOT NULL,
  post_name   TEXT    NOT NULL,
  post_sort   INTEGER NOT NULL DEFAULT 0,
  status      TEXT    NOT NULL DEFAULT '0',
  create_by   TEXT    DEFAULT '',
  create_time TEXT    DEFAULT (datetime('now')),
  update_by   TEXT    DEFAULT '',
  update_time TEXT    DEFAULT (datetime('now')),
  remark      TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_role (
  role_id             INTEGER PRIMARY KEY AUTOINCREMENT,
  role_name           TEXT    NOT NULL,
  role_key            TEXT    NOT NULL,
  role_sort           INTEGER NOT NULL DEFAULT 0,
  data_scope          TEXT    DEFAULT '1',
  menu_check_strictly INTEGER DEFAULT 1,
  dept_check_strictly INTEGER DEFAULT 1,
  status              TEXT    NOT NULL DEFAULT '0',
  del_flag            TEXT    DEFAULT '0',
  create_by           TEXT    DEFAULT '',
  create_time         TEXT    DEFAULT (datetime('now')),
  update_by           TEXT    DEFAULT '',
  update_time         TEXT    DEFAULT (datetime('now')),
  remark              TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_menu (
  menu_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  menu_name   TEXT    NOT NULL,
  parent_id   INTEGER DEFAULT 0,
  order_num   INTEGER DEFAULT 0,
  path        TEXT    DEFAULT '',
  component   TEXT    DEFAULT '',
  query       TEXT    DEFAULT '',
  route_name  TEXT    DEFAULT '',
  is_frame    INTEGER DEFAULT 1,
  is_cache    INTEGER DEFAULT 0,
  menu_type   TEXT    DEFAULT '',
  visible     TEXT    DEFAULT '0',
  status      TEXT    DEFAULT '0',
  perms       TEXT    DEFAULT '',
  icon        TEXT    DEFAULT '#',
  create_by   TEXT    DEFAULT '',
  create_time TEXT    DEFAULT (datetime('now')),
  update_by   TEXT    DEFAULT '',
  update_time TEXT    DEFAULT (datetime('now')),
  remark      TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_user_role (
  user_id INTEGER NOT NULL,
  role_id INTEGER NOT NULL,
  PRIMARY KEY (user_id, role_id)
);

CREATE TABLE IF NOT EXISTS sys_role_menu (
  role_id INTEGER NOT NULL,
  menu_id INTEGER NOT NULL,
  PRIMARY KEY (role_id, menu_id)
);

CREATE TABLE IF NOT EXISTS sys_role_dept (
  role_id INTEGER NOT NULL,
  dept_id INTEGER NOT NULL,
  PRIMARY KEY (role_id, dept_id)
);

CREATE TABLE IF NOT EXISTS sys_user_post (
  user_id INTEGER NOT NULL,
  post_id INTEGER NOT NULL,
  PRIMARY KEY (user_id, post_id)
);

CREATE TABLE IF NOT EXISTS sys_oper_log (
  oper_id        INTEGER PRIMARY KEY AUTOINCREMENT,
  trace_id       TEXT    DEFAULT '',
  title          TEXT    DEFAULT '',
  business_type  INTEGER DEFAULT 0,
  method         TEXT    DEFAULT '',
  request_method TEXT    DEFAULT '',
  operator_type  INTEGER DEFAULT 0,
  oper_name      TEXT    DEFAULT '',
  dept_name      TEXT    DEFAULT '',
  oper_url       TEXT    DEFAULT '',
  oper_ip        TEXT    DEFAULT '',
  oper_location  TEXT    DEFAULT '',
  oper_param     TEXT    DEFAULT '',
  json_result    TEXT    DEFAULT '',
  status         INTEGER DEFAULT 0,
  error_msg      TEXT    DEFAULT '',
  oper_time      TEXT    DEFAULT (datetime('now')),
  cost_time      INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS sys_dict_type (
  dict_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  dict_name   TEXT    DEFAULT '',
  dict_type   TEXT    UNIQUE,
  status      TEXT    DEFAULT '0',
  create_by   TEXT    DEFAULT '',
  create_time TEXT    DEFAULT (datetime('now')),
  update_by   TEXT    DEFAULT '',
  update_time TEXT    DEFAULT (datetime('now')),
  remark      TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_dict_data (
  dict_code   INTEGER PRIMARY KEY AUTOINCREMENT,
  dict_sort   INTEGER DEFAULT 0,
  dict_label  TEXT    DEFAULT '',
  dict_value  TEXT    DEFAULT '',
  dict_type   TEXT    DEFAULT '',
  css_class   TEXT    DEFAULT '',
  list_class  TEXT    DEFAULT '',
  is_default  TEXT    DEFAULT 'N',
  status      TEXT    DEFAULT '0',
  create_by   TEXT    DEFAULT '',
  create_time TEXT    DEFAULT (datetime('now')),
  update_by   TEXT    DEFAULT '',
  update_time TEXT    DEFAULT (datetime('now')),
  remark      TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_config (
  config_id    INTEGER PRIMARY KEY AUTOINCREMENT,
  config_name  TEXT    DEFAULT '',
  config_key   TEXT    UNIQUE,
  config_value TEXT    DEFAULT '',
  config_type  TEXT    DEFAULT 'N',
  create_by    TEXT    DEFAULT '',
  create_time  TEXT    DEFAULT (datetime('now')),
  update_by    TEXT    DEFAULT '',
  update_time  TEXT    DEFAULT (datetime('now')),
  remark       TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_logininfor (
  info_id        INTEGER PRIMARY KEY AUTOINCREMENT,
  trace_id       TEXT    DEFAULT '',
  user_name      TEXT    DEFAULT '',
  ipaddr         TEXT    DEFAULT '',
  login_location TEXT    DEFAULT '',
  browser        TEXT    DEFAULT '',
  os             TEXT    DEFAULT '',
  status         TEXT    DEFAULT '0',
  msg            TEXT    DEFAULT '',
  login_time     TEXT    DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS sys_job (
  job_id          INTEGER PRIMARY KEY AUTOINCREMENT,
  job_name        TEXT    DEFAULT '',
  job_group       TEXT    DEFAULT 'DEFAULT',
  invoke_target   TEXT    NOT NULL,
  cron_expression TEXT    DEFAULT '',
  misfire_policy  TEXT    DEFAULT '3',
  concurrent      TEXT    DEFAULT '1',
  status          TEXT    DEFAULT '0',
  create_by       TEXT    DEFAULT '',
  create_time     TEXT    DEFAULT (datetime('now')),
  update_by       TEXT    DEFAULT '',
  update_time     TEXT    DEFAULT (datetime('now')),
  remark          TEXT    DEFAULT ''
);

CREATE TABLE IF NOT EXISTS sys_job_log (
  job_log_id     INTEGER PRIMARY KEY AUTOINCREMENT,
  run_id         TEXT    DEFAULT '',
  job_name       TEXT    NOT NULL,
  job_group      TEXT    NOT NULL,
  invoke_target  TEXT    NOT NULL,
  job_message    TEXT    DEFAULT '',
  status         TEXT    DEFAULT '0',
  exception_info TEXT    DEFAULT '',
  create_time    TEXT    DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS sys_notice (
  notice_id      INTEGER PRIMARY KEY AUTOINCREMENT,
  notice_title   TEXT    NOT NULL,
  notice_type    TEXT    NOT NULL,
  notice_content TEXT    DEFAULT '',
  status         TEXT    DEFAULT '0',
  create_by      TEXT    DEFAULT '',
  create_time    TEXT    DEFAULT (datetime('now')),
  update_by      TEXT    DEFAULT '',
  update_time    TEXT    DEFAULT (datetime('now')),
  remark         TEXT    DEFAULT ''
);
