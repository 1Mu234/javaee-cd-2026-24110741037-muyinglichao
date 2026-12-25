-- =========================================================
-- KnowHub schema for MySQL 8.0+
-- Charset: utf8mb4
-- =========================================================

DROP DATABASE IF EXISTS knowhub;
CREATE DATABASE knowhub DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE knowhub;

-- ---------------- users ----------------
CREATE TABLE users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(64)  NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    nickname    VARCHAR(64)  NOT NULL,
    role        VARCHAR(32)  NOT NULL DEFAULT 'user',
    status      VARCHAR(16)  NOT NULL DEFAULT 'pending',
    api_key     VARCHAR(255) DEFAULT NULL,
    ai_base_url VARCHAR(255) DEFAULT NULL,
    ai_model    VARCHAR(128) DEFAULT NULL,
    INDEX idx_username (username),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------- categories ----------------
CREATE TABLE categories (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(128) NOT NULL UNIQUE,
    description VARCHAR(512) DEFAULT '',
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------- documents ----------------
-- 说明：upload_time 即 created_at 语义（文档上传/创建时间），用于按时间倒序排序
CREATE TABLE documents (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    title         VARCHAR(256) NOT NULL,
    file_name     VARCHAR(256) NOT NULL,
    file_path     VARCHAR(512) NOT NULL,
    content_type  VARCHAR(32)  NOT NULL,
    file_size     BIGINT       NOT NULL,
    category_id   INT          DEFAULT NULL,
    content       MEDIUMTEXT,
    upload_time   DATETIME     NOT NULL,
    INDEX idx_category (category_id),
    INDEX idx_upload_time (upload_time),
    CONSTRAINT fk_doc_cat FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------- qa_records ----------------
CREATE TABLE qa_records (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    user_id        INT          DEFAULT NULL,
    question       TEXT         NOT NULL,
    answer         MEDIUMTEXT,
    doc_references VARCHAR(1024) DEFAULT '',
    create_time    DATETIME     NOT NULL,
    INDEX idx_user (user_id),
    INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------- seed ----------------
-- 密码暂存明文 123456；首次登录成功后会自动升级为 BCrypt 哈希（见 UserService.login）
INSERT INTO users (username, password, nickname, role, status) VALUES
    ('admin', '123456', 'Admin', 'admin', 'approved'),
    ('user',  '123456', 'User',  'user',  'approved');

-- =========================================================
-- 已有旧库迁移（如果你的库是旧版表结构，执行下面 ALTER 即可，无需重建）
-- ALTER TABLE users ADD COLUMN status VARCHAR(16) NOT NULL DEFAULT 'approved';
-- ALTER TABLE users ADD COLUMN api_key VARCHAR(255) DEFAULT NULL;
-- ALTER TABLE users ADD COLUMN ai_base_url VARCHAR(255) DEFAULT NULL;
-- ALTER TABLE users ADD COLUMN ai_model VARCHAR(128) DEFAULT NULL;
-- ALTER TABLE users MODIFY COLUMN password VARCHAR(255) NOT NULL;
-- ========================================================

INSERT INTO categories (name, description) VALUES
    ('Tech',    'Technical docs'),
    ('Product', 'Product manuals'),
    ('Policy',  'Internal policies');
