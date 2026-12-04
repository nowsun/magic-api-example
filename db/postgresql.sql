-- =====================================================================
-- magic-api SaaS example —— PostgreSQL 建表脚本
-- 对应 magic-api-example-master 的数据库存储（resource.type = database）
-- 与 db/sqlserver.sql 对应，适用于 PostgreSQL 9.6 及以上版本。
-- =====================================================================

-- 可选：创建数据库（按需修改名称）
-- CREATE DATABASE magic_api;

-- 可选：建一个最小权限的应用账号
-- CREATE ROLE magic_api_app LOGIN PASSWORD 'replace-with-a-database-password';

-- =====================================================================
-- 1. magic_api_file_v2 —— 接口/函数脚本存储
-- =====================================================================
CREATE TABLE IF NOT EXISTS magic_api_file_v2 (
    file_path    varchar(512) PRIMARY KEY,
    file_content text
);

-- =====================================================================
-- 2. magic_backup_record_v2 —— 备份历史存储
-- =====================================================================
-- content 对应 Java 端 byte[]（Backup.content），故用 bytea。
CREATE TABLE IF NOT EXISTS magic_backup_record_v2 (
    id          varchar(32) NOT NULL,
    create_date bigint      NOT NULL,
    tag         varchar(32),
    type        varchar(32),
    name        varchar(64),
    content     bytea,
    create_by   varchar(64),
    PRIMARY KEY (id, create_date)
);

-- =====================================================================
-- 3. magic_api_access —— 租户访问凭据
-- =====================================================================
-- access_key_secret_hash 存的是明文的 SHA-256 小写十六进制摘要，不存明文。
-- 说明：SQL Server 版（db/sqlserver.sql）额外含 access_key_secret / remark 两列，
--       但应用代码并不读取它们；本 PG 版保持与 README 一致的字段集，不含明文密钥列。
CREATE TABLE IF NOT EXISTS magic_api_access (
    id                       bigserial   PRIMARY KEY,
    tenant_id                bigint      NOT NULL,
    user_id                  bigint,
    user_no                  varchar(64),
    user_name                varchar(128),
    access_key_id            varchar(128) NOT NULL UNIQUE,
    access_key_secret        char(64)     NULL,
    access_key_secret_hash   char(64)     NOT NULL,
    status                   int2         NOT NULL DEFAULT 1,
    expires_at               timestamptz,
    created_at               timestamptz  NOT NULL DEFAULT current_timestamp
);

-- =====================================================================
-- 已部署环境的升级：若 magic_api_access 已存在但缺少用户信息列，则补齐。
-- （新部署上面的 CREATE TABLE 已包含这些列，此段可安全重复执行。）
-- =====================================================================
ALTER TABLE magic_api_access ADD COLUMN IF NOT EXISTS user_id   bigint;
ALTER TABLE magic_api_access ADD COLUMN IF NOT EXISTS user_no   varchar(64);
ALTER TABLE magic_api_access ADD COLUMN IF NOT EXISTS user_name varchar(128);

-- 可选：为字段补充注释，便于维护
COMMENT ON COLUMN magic_api_access.user_id   IS '绑定用户ID（对应脚本变量 userId，Java long）';
COMMENT ON COLUMN magic_api_access.user_no   IS '用户编号（对应脚本变量 userNo）';
COMMENT ON COLUMN magic_api_access.user_name IS '用户名称（对应脚本变量 userName）';

-- =====================================================================
-- 授权：应用账号对资源表/备份表具备增删改查，对凭据表只读
-- =====================================================================
-- GRANT SELECT, INSERT, UPDATE, DELETE ON magic_api_file_v2     TO magic_api_app;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON magic_backup_record_v2 TO magic_api_app;
-- GRANT SELECT                          ON magic_api_access      TO magic_api_app;

-- =====================================================================
-- 4. 租户凭据种子数据（示例，请勿提交真实密钥）
-- =====================================================================
-- 用 pgcrypto 的 digest() 计算明文密钥的 SHA-256 摘要（小写十六进制）。
-- access_key_secret_hash 存的是摘要，不存明文。
--
-- CREATE EXTENSION IF NOT EXISTS pgcrypto;
-- INSERT INTO magic_api_access (tenant_id, user_id, user_no, user_name, access_key_id, access_key_secret_hash)
-- VALUES (123456789012345, 1001, 'U001', '示例用户', 'replace-with-access-key-id',
--         encode(digest('replace-with-access-key-secret', 'sha256'), 'hex'));
