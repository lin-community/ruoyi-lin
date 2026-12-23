-- RuoYi-Lin MySQL 8.0 Schema (100% compatible with RuoYi-Vue v3.9.2)
-- Charset: utf8mb4 / InnoDB

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Department table
CREATE TABLE IF NOT EXISTS `sys_dept` (
  `dept_id`     BIGINT      NOT NULL AUTO_INCREMENT COMMENT 'Department ID',
  `parent_id`   BIGINT      DEFAULT 0               COMMENT 'Parent dept ID',
  `ancestors`   VARCHAR(50) DEFAULT ''              COMMENT 'Ancestors list',
  `dept_name`   VARCHAR(30) DEFAULT ''              COMMENT 'Department name',
  `order_num`   INT         DEFAULT 0               COMMENT 'Display order',
  `leader`      VARCHAR(20) DEFAULT NULL            COMMENT 'Leader',
  `phone`       VARCHAR(11) DEFAULT NULL            COMMENT 'Phone',
  `email`       VARCHAR(50) DEFAULT NULL            COMMENT 'Email',
  `status`      CHAR(1)     DEFAULT '0'             COMMENT 'Status (0=normal 1=disabled)',
  `del_flag`    CHAR(1)     DEFAULT '0'             COMMENT 'Delete flag (0=exists 2=deleted)',
  `create_by`   VARCHAR(64) DEFAULT ''              COMMENT 'Created by',
  `create_time` DATETIME    DEFAULT CURRENT_TIMESTAMP,
  `update_by`   VARCHAR(64) DEFAULT ''              COMMENT 'Updated by',
  `update_time` DATETIME    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`dept_id`)
) ENGINE=InnoDB AUTO_INCREMENT=200 DEFAULT CHARSET=utf8mb4 COMMENT='Department table';

-- 2. User table
CREATE TABLE IF NOT EXISTS `sys_user` (
  `user_id`     BIGINT       NOT NULL AUTO_INCREMENT COMMENT 'User ID',
  `dept_id`     BIGINT       DEFAULT NULL            COMMENT 'Department ID',
  `user_name`   VARCHAR(30)  NOT NULL                COMMENT 'Login account',
  `nick_name`   VARCHAR(30)  NOT NULL                COMMENT 'Display nickname',
  `user_type`   VARCHAR(2)   DEFAULT '00'            COMMENT 'User type (00=system)',
  `email`       VARCHAR(50)  DEFAULT ''              COMMENT 'Email',
  `phonenumber` VARCHAR(11)  DEFAULT ''              COMMENT 'Mobile number',
  `sex`         CHAR(1)      DEFAULT '0'             COMMENT 'Gender (0=male 1=female 2=unknown)',
  `avatar`      VARCHAR(100) DEFAULT ''              COMMENT 'Avatar URL',
  `password`    VARCHAR(255) DEFAULT ''              COMMENT 'Password hash ($argon2id$ or legacy $2b$)',
  `status`      CHAR(1)      DEFAULT '0'             COMMENT 'Status (0=normal 1=disabled)',
  `del_flag`    CHAR(1)      DEFAULT '0'             COMMENT 'Delete flag (0=exists 2=deleted)',
  `login_ip`    VARCHAR(128) DEFAULT ''              COMMENT 'Last login IP',
  `login_date`  DATETIME     DEFAULT NULL            COMMENT 'Last login time',
  `create_by`   VARCHAR(64)  DEFAULT '',
  `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`   VARCHAR(64)  DEFAULT '',
  `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`      VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_sys_user_name` (`user_name`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='User table';

-- 3. Post table
CREATE TABLE IF NOT EXISTS `sys_post` (
  `post_id`     BIGINT       NOT NULL AUTO_INCREMENT,
  `post_code`   VARCHAR(64)  NOT NULL,
  `post_name`   VARCHAR(50)  NOT NULL,
  `post_sort`   INT          NOT NULL DEFAULT 0,
  `status`      CHAR(1)      NOT NULL DEFAULT '0',
  `create_by`   VARCHAR(64)  DEFAULT '',
  `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`   VARCHAR(64)  DEFAULT '',
  `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`      VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`post_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COMMENT='Post table';

-- 4. Role table
CREATE TABLE IF NOT EXISTS `sys_role` (
  `role_id`             BIGINT       NOT NULL AUTO_INCREMENT,
  `role_name`           VARCHAR(30)  NOT NULL,
  `role_key`            VARCHAR(100) NOT NULL,
  `role_sort`           INT          NOT NULL DEFAULT 0,
  `data_scope`          CHAR(1)      DEFAULT '1' COMMENT '1=all 2=custom 3=dept 4=dept+child 5=self',
  `menu_check_strictly` TINYINT(1)   DEFAULT 1,
  `dept_check_strictly` TINYINT(1)   DEFAULT 1,
  `status`              CHAR(1)      NOT NULL DEFAULT '0',
  `del_flag`            CHAR(1)      DEFAULT '0',
  `create_by`           VARCHAR(64)  DEFAULT '',
  `create_time`         DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`           VARCHAR(64)  DEFAULT '',
  `update_time`         DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`              VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Role table';

-- 5. Menu table
CREATE TABLE IF NOT EXISTS `sys_menu` (
  `menu_id`     BIGINT       NOT NULL AUTO_INCREMENT,
  `menu_name`   VARCHAR(50)  NOT NULL,
  `parent_id`   BIGINT       DEFAULT 0,
  `order_num`   INT          DEFAULT 0,
  `path`        VARCHAR(200) DEFAULT '',
  `component`   VARCHAR(255) DEFAULT NULL,
  `query`       VARCHAR(255) DEFAULT NULL,
  `route_name`  VARCHAR(50)  DEFAULT '',
  `is_frame`    INT          DEFAULT 1,
  `is_cache`    INT          DEFAULT 0,
  `menu_type`   CHAR(1)      DEFAULT '' COMMENT 'M=dir C=menu F=button',
  `visible`     CHAR(1)      DEFAULT '0',
  `status`      CHAR(1)      DEFAULT '0',
  `perms`       VARCHAR(100) DEFAULT NULL,
  `icon`        VARCHAR(100) DEFAULT '#',
  `create_by`   VARCHAR(64)  DEFAULT '',
  `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`   VARCHAR(64)  DEFAULT '',
  `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`      VARCHAR(500) DEFAULT '',
  PRIMARY KEY (`menu_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2000 DEFAULT CHARSET=utf8mb4 COMMENT='Menu permission table';

-- 6. User-Role relation
CREATE TABLE IF NOT EXISTS `sys_user_role` (
  `user_id` BIGINT NOT NULL,
  `role_id` BIGINT NOT NULL,
  PRIMARY KEY (`user_id`, `role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='User and role relation';

-- 7. Role-Menu relation
CREATE TABLE IF NOT EXISTS `sys_role_menu` (
  `role_id` BIGINT NOT NULL,
  `menu_id` BIGINT NOT NULL,
  PRIMARY KEY (`role_id`, `menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Role and menu relation';

-- 8. Role-Dept relation (Custom DataScope = 2)
CREATE TABLE IF NOT EXISTS `sys_role_dept` (
  `role_id` BIGINT NOT NULL,
  `dept_id` BIGINT NOT NULL,
  PRIMARY KEY (`role_id`, `dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Role and department relation';

-- 9. User-Post relation
CREATE TABLE IF NOT EXISTS `sys_user_post` (
  `user_id` BIGINT NOT NULL,
  `post_id` BIGINT NOT NULL,
  PRIMARY KEY (`user_id`, `post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='User and post relation';

-- 10. Operation log (UUIDv7 trace_id alongside BIGINT oper_id for dual-track compatibility)
CREATE TABLE IF NOT EXISTS `sys_oper_log` (
  `oper_id`        BIGINT        NOT NULL AUTO_INCREMENT,
  `trace_id`       CHAR(36)      DEFAULT '' COMMENT 'CSPRNG-UUIDv7 audit ID',
  `title`          VARCHAR(50)   DEFAULT '',
  `business_type`  INT           DEFAULT 0,
  `method`         VARCHAR(200)  DEFAULT '',
  `request_method` VARCHAR(10)   DEFAULT '',
  `operator_type`  INT           DEFAULT 0,
  `oper_name`      VARCHAR(50)   DEFAULT '',
  `dept_name`      VARCHAR(50)   DEFAULT '',
  `oper_url`       VARCHAR(255)  DEFAULT '',
  `oper_ip`        VARCHAR(128)  DEFAULT '',
  `oper_location`  VARCHAR(255)  DEFAULT '',
  `oper_param`     VARCHAR(2000) DEFAULT '',
  `json_result`    VARCHAR(2000) DEFAULT '',
  `status`         INT           DEFAULT 0,
  `error_msg`      VARCHAR(2000) DEFAULT '',
  `oper_time`      DATETIME      DEFAULT CURRENT_TIMESTAMP,
  `cost_time`      BIGINT        DEFAULT 0,
  PRIMARY KEY (`oper_id`),
  KEY `idx_sys_oper_log_time` (`oper_time`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Operation audit log';

-- 11. Dict type table
CREATE TABLE IF NOT EXISTS `sys_dict_type` (
  `dict_id`     BIGINT       NOT NULL AUTO_INCREMENT,
  `dict_name`   VARCHAR(100) DEFAULT '',
  `dict_type`   VARCHAR(100) DEFAULT '',
  `status`      CHAR(1)      DEFAULT '0',
  `create_by`   VARCHAR(64)  DEFAULT '',
  `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`   VARCHAR(64)  DEFAULT '',
  `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`      VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`dict_id`),
  UNIQUE KEY `uk_sys_dict_type` (`dict_type`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Dictionary type table';

-- 12. Dict data table
CREATE TABLE IF NOT EXISTS `sys_dict_data` (
  `dict_code`   BIGINT       NOT NULL AUTO_INCREMENT,
  `dict_sort`   INT          DEFAULT 0,
  `dict_label`  VARCHAR(100) DEFAULT '',
  `dict_value`  VARCHAR(100) DEFAULT '',
  `dict_type`   VARCHAR(100) DEFAULT '',
  `css_class`   VARCHAR(100) DEFAULT NULL,
  `list_class`  VARCHAR(100) DEFAULT NULL,
  `is_default`  CHAR(1)      DEFAULT 'N',
  `status`      CHAR(1)      DEFAULT '0',
  `create_by`   VARCHAR(64)  DEFAULT '',
  `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`   VARCHAR(64)  DEFAULT '',
  `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`      VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`dict_code`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Dictionary data table';

-- 13. Parameter config table
CREATE TABLE IF NOT EXISTS `sys_config` (
  `config_id`    INT          NOT NULL AUTO_INCREMENT,
  `config_name`  VARCHAR(100) DEFAULT '',
  `config_key`   VARCHAR(100) DEFAULT '',
  `config_value` VARCHAR(500) DEFAULT '',
  `config_type`  CHAR(1)      DEFAULT 'N',
  `create_by`    VARCHAR(64)  DEFAULT '',
  `create_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`    VARCHAR(64)  DEFAULT '',
  `update_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`       VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (`config_id`),
  UNIQUE KEY `uk_sys_config_key` (`config_key`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='System config table';

-- 14. Login audit log table
CREATE TABLE IF NOT EXISTS `sys_logininfor` (
  `info_id`        BIGINT       NOT NULL AUTO_INCREMENT,
  `trace_id`       CHAR(36)     DEFAULT '' COMMENT 'CSPRNG-UUIDv7 audit ID',
  `user_name`      VARCHAR(50)  DEFAULT '',
  `ipaddr`         VARCHAR(128) DEFAULT '',
  `login_location` VARCHAR(255) DEFAULT '',
  `browser`        VARCHAR(50)  DEFAULT '',
  `os`             VARCHAR(50)  DEFAULT '',
  `status`         CHAR(1)      DEFAULT '0' COMMENT '0=success 1=fail',
  `msg`            VARCHAR(255) DEFAULT '',
  `login_time`     DATETIME     DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`info_id`),
  KEY `idx_sys_logininfor_time` (`login_time`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Login audit log';

-- 15. Scheduled job table (whitelist target only, ZERO reflection/eval)
CREATE TABLE IF NOT EXISTS `sys_job` (
  `job_id`          BIGINT       NOT NULL AUTO_INCREMENT,
  `job_name`        VARCHAR(64)  DEFAULT '',
  `job_group`       VARCHAR(64)  DEFAULT 'DEFAULT',
  `invoke_target`   VARCHAR(128) NOT NULL COMMENT 'Must exist in explicit cron whitelist',
  `cron_expression` VARCHAR(255) DEFAULT '',
  `misfire_policy`  VARCHAR(20)  DEFAULT '3',
  `concurrent`      CHAR(1)      DEFAULT '1',
  `status`          CHAR(1)      DEFAULT '0' COMMENT '0=normal 1=paused',
  `create_by`       VARCHAR(64)  DEFAULT '',
  `create_time`     DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`       VARCHAR(64)  DEFAULT '',
  `update_time`     DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`          VARCHAR(500) DEFAULT '',
  PRIMARY KEY (`job_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Scheduled job table';

-- 16. Scheduled job execution log
CREATE TABLE IF NOT EXISTS `sys_job_log` (
  `job_log_id`     BIGINT        NOT NULL AUTO_INCREMENT,
  `run_id`         VARCHAR(36)   DEFAULT '' COMMENT 'ULID run correlation ID',
  `job_name`       VARCHAR(64)   NOT NULL,
  `job_group`      VARCHAR(64)   NOT NULL,
  `invoke_target`  VARCHAR(128)  NOT NULL,
  `job_message`    VARCHAR(500)  DEFAULT '',
  `status`         CHAR(1)       DEFAULT '0',
  `exception_info` VARCHAR(2000) DEFAULT '',
  `create_time`    DATETIME      DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`job_log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COMMENT='Scheduled job execution log';

-- 17. Notice / announcement table
CREATE TABLE IF NOT EXISTS `sys_notice` (
  `notice_id`      INT          NOT NULL AUTO_INCREMENT,
  `notice_title`   VARCHAR(50)  NOT NULL,
  `notice_type`    CHAR(1)      NOT NULL COMMENT '1=notice 2=announcement',
  `notice_content` LONGTEXT     DEFAULT NULL,
  `status`         CHAR(1)      DEFAULT '0',
  `create_by`      VARCHAR(64)  DEFAULT '',
  `create_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP,
  `update_by`      VARCHAR(64)  DEFAULT '',
  `update_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `remark`         VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`notice_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COMMENT='System notice table';

-- Seed baseline departments, roles, posts, configs, and whitelist jobs
INSERT IGNORE INTO `sys_dept` (`dept_id`, `parent_id`, `ancestors`, `dept_name`, `order_num`, `leader`, `phone`, `email`, `status`) VALUES
(100, 0,   '0',         'RuoYi-Lin Tech',  0, 'Lin Admin', '15888888888', 'admin@ruoyi-lin.dev', '0'),
(101, 100, '0,100',     'HQ Engineering',  1, 'Alice',     '15888888881', 'hq@ruoyi-lin.dev',    '0'),
(102, 100, '0,100',     'Cloud Branch',    2, 'Bob',       '15888888882', 'cloud@ruoyi-lin.dev', '0'),
(103, 101, '0,100,101', 'R&D Platform',    1, 'Carol',     '15888888883', 'rd@ruoyi-lin.dev',    '0'),
(104, 101, '0,100,101', 'Security Ops',    2, 'Dave',      '15888888884', 'sec@ruoyi-lin.dev',   '0');

INSERT IGNORE INTO `sys_role` (`role_id`, `role_name`, `role_key`, `role_sort`, `data_scope`, `status`, `remark`) VALUES
(1, 'Super Admin',   'admin',    1, '1', '0', 'Full system administrator'),
(2, 'Dept Manager',  'manager',  2, '4', '0', 'Department and sub-departments'),
(3, 'Common User',   'common',   3, '5', '0', 'Self-only data scope');

INSERT IGNORE INTO `sys_post` (`post_id`, `post_code`, `post_name`, `post_sort`, `status`) VALUES
(1, 'ceo',  'Chief Executive',   1, '0'),
(2, 'se',   'Principal Engineer', 2, '0'),
(3, 'hr',   'People Ops',        3, '0'),
(4, 'user', 'Staff Member',      4, '0');

INSERT IGNORE INTO `sys_config` (`config_id`, `config_name`, `config_key`, `config_value`, `config_type`, `remark`) VALUES
(1, 'Captcha Enabled', 'sys.account.captchaEnabled', 'true', 'Y', 'Enable image captcha on login'),
(2, 'UI Theme',        'sys.index.skinName',         'lin-cyan', 'Y', 'Modern Lin Cyan Editorial theme'),
(3, 'Side Theme',      'sys.index.sideTheme',        'theme-light', 'Y', 'Sidebar theme');

INSERT IGNORE INTO `sys_job` (`job_id`, `job_name`, `job_group`, `invoke_target`, `cron_expression`, `misfire_policy`, `concurrent`, `status`, `remark`) VALUES
(1, 'Cache Sweeper',   'SYSTEM',  'ryCleanExpiredCache', '0 */10 * * *', '3', '1', '0', 'Purge expired cache entries'),
(2, 'System Heartbeat','DEFAULT', 'ryHeartbeat',         '*/5 * * * *',  '3', '1', '0', 'Emit runtime heartbeat');

SET FOREIGN_KEY_CHECKS = 1;
