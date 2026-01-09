
DROP DATABASE IF EXISTS social_network_mini;
CREATE DATABASE social_network_mini
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE social_network_mini;

-- =========================================================
-- 1) TABLES (theo đúng schema bạn gửi)
-- =========================================================

CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  gender ENUM('Nam', 'Nữ') NOT NULL DEFAULT 'Nam',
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
  CONSTRAINT posts_fk_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  content TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT comments_fk_posts
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
    ON DELETE CASCADE,
  CONSTRAINT comments_fk_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE likes (
  post_id INT NOT NULL,
  user_id INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  CONSTRAINT likes_fk_posts
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
    ON DELETE CASCADE,
  CONSTRAINT likes_fk_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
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
  is_read BOOLEAN DEFAULT FALSE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT notifications_fk_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Index mẫu (không bắt buộc cho bài view nhưng giữ đúng file đề)
CREATE INDEX posts_created_at_ix ON posts (created_at DESC);
CREATE INDEX messages_created_at_ix ON messages (created_at DESC);

-- =========================================================
-- 2) DATA MẪU (chỉ cần vài dòng là đủ test view)
-- =========================================================
INSERT INTO users(username, full_name, gender, email, password, birthdate, hometown) VALUES
('an',   'Nguyễn Văn An',   'Nam', 'an@gmail.com',   '123', '1990-01-01', 'Hà Nội'),
('binh', 'Trần Thị Bình',   'Nữ',  'binh@gmail.com', '123', '1992-02-15', 'TP.HCM'),
('minh', 'Nguyễn Minh',     'Nam', 'minh@gmail.com', '123', '1990-12-01', 'Hà Nội'),
('son',  'Nguyễn Thành Sơn','Nam', 'son@gmail.com',  '123', '1994-03-19', 'TP.HCM'),
('hoa',  'Ngô Mai Hoa',     'Nữ',  'hoa@gmail.com',  '123', '1995-04-18', 'Đà Nẵng');

-- =========================================================
-- (2) Tạo VIEW view_users_firstname: chỉ những user có họ "Nguyễn"
-- =========================================================
DROP VIEW IF EXISTS view_users_firstname;

CREATE VIEW view_users_firstname AS
SELECT
  user_id,
  username,
  full_name,
  email,
  created_at
FROM users
WHERE full_name LIKE 'Nguyễn %' OR full_name = 'Nguyễn';

-- =========================================================
-- (3) Hiển thị view vừa tạo
-- =========================================================
SELECT * FROM view_users_firstname
ORDER BY created_at DESC;

-- =========================================================
-- (4) Thêm 1 user mới có họ "Nguyễn" -> kiểm tra view
-- =========================================================
INSERT INTO users(username, full_name, gender, email, password, birthdate, hometown)
VALUES
('nguyen_test', 'Nguyễn Văn Test', 'Nam', 'nguyen_test@gmail.com', '123', '1999-01-01', 'Hà Nội');

SELECT * FROM view_users_firstname
WHERE username = 'nguyen_test';

-- =========================================================
-- (5) Xóa user vừa thêm -> kiểm tra view
-- =========================================================
DELETE FROM users
WHERE username = 'nguyen_test';

SELECT * FROM view_users_firstname
WHERE username = 'nguyen_test';

