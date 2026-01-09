
DROP DATABASE IF EXISTS social_network_pro;
CREATE DATABASE social_network_pro
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE social_network_pro;

-- 1) Xóa bảng theo đúng thứ tự FK (nếu chạy lại trong DB khác)
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS friends;
DROP TABLE IF EXISTS likes;
DROP TABLE IF EXISTS comments;
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS users;

-- =====================================================
-- 2) TẠO BẢNG THEO ERD
-- =====================================================

-- USERS
CREATE TABLE users (
  user_id    INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(50)  NOT NULL UNIQUE,
  full_name  VARCHAR(100) NOT NULL,
  gender     ENUM('Nam','Nữ') NOT NULL DEFAULT 'Nam',
  email      VARCHAR(100) NOT NULL UNIQUE,
  password   VARCHAR(100) NOT NULL,
  birthdate  DATE,
  hometown   VARCHAR(100),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- POSTS
CREATE TABLE posts (
  post_id    INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT NOT NULL,
  content    TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_posts_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- COMMENTS
CREATE TABLE comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  post_id    INT NOT NULL,
  user_id    INT NOT NULL,
  content    TEXT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_comments_posts
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_comments_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- LIKES (PK kép để tránh 1 user like 1 post nhiều lần)
CREATE TABLE likes (
  post_id    INT NOT NULL,
  user_id    INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (post_id, user_id),
  CONSTRAINT fk_likes_posts
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_likes_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- FRIENDS
CREATE TABLE friends (
  user_id    INT NOT NULL,
  friend_id  INT NOT NULL,
  status     ENUM('pending','accepted','blocked') DEFAULT 'pending',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, friend_id),
  CONSTRAINT fk_friends_user1 FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_friends_user2 FOREIGN KEY (friend_id) REFERENCES users(user_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- MESSAGES
CREATE TABLE messages (
  message_id  INT AUTO_INCREMENT PRIMARY KEY,
  sender_id   INT NOT NULL,
  receiver_id INT NOT NULL,
  content     TEXT NOT NULL,
  created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_messages_sender FOREIGN KEY (sender_id) REFERENCES users(user_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_messages_receiver FOREIGN KEY (receiver_id) REFERENCES users(user_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- NOTIFICATIONS
CREATE TABLE notifications (
  notification_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id         INT NOT NULL,
  type            VARCHAR(50),
  content         VARCHAR(255),
  is_read         TINYINT(1) DEFAULT 0,
  created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notifications_users
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- (Tùy chọn) một vài index cơ bản hay dùng
CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_created_at ON posts(created_at);
CREATE INDEX idx_users_hometown ON users(hometown);

-- =====================================================
-- 3) INSERT DỮ LIỆU MẪU (đủ để có user có > 5 bài)
-- =====================================================

INSERT INTO users(username, full_name, gender, email, password, birthdate, hometown) VALUES
('an',    'Nguyễn Văn An',   'Nam', 'an@gmail.com',   '123', '1990-01-01', 'Hà Nội'),
('binh',  'Trần Thị Bình',   'Nữ',  'binh@gmail.com', '123', '1992-02-15', 'TP.HCM'),
('chi',   'Lê Minh Chi',     'Nữ',  'chi@gmail.com',  '123', '1991-03-10', 'Đà Nẵng'),
('duy',   'Phạm Quốc Duy',   'Nam', 'duy@gmail.com',  '123', '1990-05-20', 'Hải Phòng'),
('ha',    'Vũ Thu Hà',       'Nữ',  'ha@gmail.com',   '123', '1994-07-25', 'Hà Nội'),
('hieu',  'Đặng Hữu Hiếu',   'Nam', 'hieu@gmail.com', '123', '1993-11-30', 'TP.HCM');

-- User 1 (an) đăng 7 bài => total_posts > 5
INSERT INTO posts(user_id, content, created_at) VALUES
(1,'Post 1 của An','2026-01-01 08:00:00'),
(1,'Post 2 của An','2026-01-02 09:00:00'),
(1,'Post 3 của An','2026-01-03 10:00:00'),
(1,'Post 4 của An','2026-01-04 11:00:00'),
(1,'Post 5 của An','2026-01-05 12:00:00'),
(1,'Post 6 của An','2026-01-06 13:00:00'),
(1,'Post 7 của An','2026-01-07 14:00:00');

-- User 2 đăng 3 bài
INSERT INTO posts(user_id, content, created_at) VALUES
(2,'Post 1 của Bình','2026-02-01 08:00:00'),
(2,'Post 2 của Bình','2026-02-02 09:00:00'),
(2,'Post 3 của Bình','2026-02-03 10:00:00');

-- User 5 đăng 6 bài => total_posts > 5
INSERT INTO posts(user_id, content, created_at) VALUES
(5,'Post 1 của Hà','2026-03-01 08:00:00'),
(5,'Post 2 của Hà','2026-03-02 09:00:00'),
(5,'Post 3 của Hà','2026-03-03 10:00:00'),
(5,'Post 4 của Hà','2026-03-04 11:00:00'),
(5,'Post 5 của Hà','2026-03-05 12:00:00'),
(5,'Post 6 của Hà','2026-03-06 13:00:00');

-- Một ít comment/like cho giống mạng xã hội (không bắt buộc cho bài 6)
INSERT INTO comments(post_id, user_id, content) VALUES
(1,2,'Nice!'),
(1,3,'Hay đó'),
(8,1,'Chúc mừng bài mới');

INSERT INTO likes(post_id, user_id) VALUES
(1,2),(1,3),(8,1),(9,1);

-- =====================================================
-- 4) BÀI 6: TẠO VIEW + TRUY VẤN
-- =====================================================

DROP VIEW IF EXISTS view_users_summary;

-- View: user_id, username, total_posts
CREATE VIEW view_users_summary AS
SELECT
  u.user_id,
  u.username,
  COUNT(p.post_id) AS total_posts
FROM users u
LEFT JOIN posts p
  ON p.user_id = u.user_id
GROUP BY u.user_id, u.username;

-- Truy vấn: lấy user có total_posts > 5
SELECT
  user_id,
  username,
  total_posts
FROM view_users_summary
WHERE total_posts > 5
ORDER BY total_posts DESC, username ASC;

