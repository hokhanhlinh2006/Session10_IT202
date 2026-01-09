
SET SESSION cte_max_recursion_depth = 100000;

-- =========================
-- 0) TẠO DATABASE
-- =========================
DROP DATABASE IF EXISTS social_network_pro;

CREATE DATABASE social_network_pro
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE social_network_pro;

-- =========================
-- 1) TẠO BẢNG (theo ERD)
-- =========================

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  gender ENUM('Nam','Nữ') NOT NULL DEFAULT 'Nam',
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(100) NOT NULL,
  birthdate DATE,
  hometown VARCHAR(100),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE posts (
  post_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT posts_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT comments_fk_posts FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
  CONSTRAINT comments_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE likes (
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  CONSTRAINT likes_fk_posts FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
  CONSTRAINT likes_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE friends (
  user_id INT NOT NULL,
  friend_id INT NOT NULL,
  status ENUM('pending','accepted','blocked') DEFAULT 'pending',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, friend_id),
  CONSTRAINT friends_fk_user1 FOREIGN KEY (user_id) REFERENCES users(user_id),
  CONSTRAINT friends_fk_user2 FOREIGN KEY (friend_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE messages (
  message_id INT AUTO_INCREMENT PRIMARY KEY,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT messages_fk_sender FOREIGN KEY (sender_id) REFERENCES users(user_id),
  CONSTRAINT messages_fk_receiver FOREIGN KEY (receiver_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type VARCHAR(50),
  content VARCHAR(255),
  is_read TINYINT(1) DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT notifications_fk_users FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index mẫu (không phải yêu cầu chính của bài 3, nhưng hay có sẵn)
CREATE INDEX posts_created_at_ix ON posts (created_at DESC);
CREATE INDEX messages_created_at_ix ON messages (created_at DESC);

-- =========================
-- 2) SINH DỮ LIỆU MẪU (đủ lớn để thấy khác biệt)
-- =========================

-- 2.1) Tạo 5000 users, trong đó có nhiều 'Hà Nội' để query
WITH RECURSIVE seq AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM seq WHERE n < 5000
)
INSERT INTO users(username, full_name, gender, email, password, birthdate, hometown, created_at)
SELECT
  CONCAT('user', n) AS username,
  CONCAT('User ', n) AS full_name,
  IF(n % 2 = 0, 'Nam', 'Nữ') AS gender,
  CONCAT('user', n, '@example.com') AS email,
  '123' AS password,
  DATE_ADD('1990-01-01', INTERVAL (n % 9000) DAY) AS birthdate,
  CASE
    WHEN n % 5 = 0 THEN 'Hà Nội'
    WHEN n % 5 = 1 THEN 'TP.HCM'
    WHEN n % 5 = 2 THEN 'Đà Nẵng'
    WHEN n % 5 = 3 THEN 'Hải Phòng'
    ELSE 'Cần Thơ'
  END AS hometown,
  DATE_SUB(NOW(), INTERVAL n MINUTE) AS created_at
FROM seq;

-- 2.2) Tạo 20000 posts rải đều theo user_id
WITH RECURSIVE seqp AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM seqp WHERE n < 20000
)
INSERT INTO posts(user_id, content, created_at)
SELECT
  (n % 5000) + 1 AS user_id,
  CONCAT('Post content #', n, ' - demo data') AS content,
  DATE_SUB(NOW(), INTERVAL n SECOND) AS created_at
FROM seqp;

-- (Optional) vài comments/likes để giống mạng xã hội (không ảnh hưởng bài index hometown)
WITH RECURSIVE seqc AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM seqc WHERE n < 3000
)
INSERT INTO comments(post_id, user_id, content, created_at)
SELECT
  (n % 20000) + 1,
  (n % 5000) + 1,
  CONCAT('Comment #', n),
  NOW()
FROM seqc;

WITH RECURSIVE seql AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM seql WHERE n < 5000
)
INSERT INTO likes(post_id, user_id, created_at)
SELECT
  (n % 20000) + 1,
  (n % 5000) + 1,
  NOW()
FROM seql
ON DUPLICATE KEY UPDATE created_at = VALUES(created_at);

-- =========================
-- 3) YÊU CẦU BÀI 3
-- =========================

-- (2) Truy vấn tìm tất cả user ở Hà Nội + EXPLAIN ANALYZE (TRƯỚC khi tạo index)
EXPLAIN ANALYZE
SELECT *
FROM users
WHERE hometown = 'Hà Nội';

-- (3) Tạo chỉ mục idx_hometown cho cột hometown
CREATE INDEX idx_hometown ON users(hometown);

-- (4) Chạy lại EXPLAIN ANALYZE (SAU khi tạo index) để so sánh
EXPLAIN ANALYZE
SELECT *
FROM users
WHERE hometown = 'Hà Nội';

-- (6) Xóa chỉ mục idx_hometown
DROP INDEX idx_hometown ON users;

-- Kiểm tra index còn hay không (tùy chọn)
SHOW INDEX FROM users;
