
USE social_network_pro;

-- 2.1) EXPLAIN ANALYZE TRƯỚC khi tạo index
EXPLAIN ANALYZE
SELECT post_id, content, created_at
FROM posts
WHERE user_id = 1
  AND created_at >= '2026-01-01 00:00:00'
  AND created_at <  '2027-01-01 00:00:00';

-- (Tùy chọn) chạy query thường để xem kết quả
SELECT post_id, content, created_at
FROM posts
WHERE user_id = 1
  AND created_at >= '2026-01-01 00:00:00'
  AND created_at <  '2027-01-01 00:00:00';

-- 2.2) Tạo composite index theo yêu cầu
CREATE INDEX idx_created_at_user_id ON posts(created_at, user_id);

-- 2.3) EXPLAIN ANALYZE SAU khi tạo index
EXPLAIN ANALYZE
SELECT post_id, content, created_at
FROM posts
WHERE user_id = 1
  AND created_at >= '2026-01-01 00:00:00'
  AND created_at <  '2027-01-01 00:00:00';

-- (Tùy chọn) kiểm tra index trên posts
SHOW INDEX FROM posts;


-- =====================================================
-- (3) UNIQUE INDEX: idx_email trên users(email)
-- Query: tìm user có email = 'an@gmail.com'
-- Trả về: user_id, username, email
-- =====================================================

-- 3.1) EXPLAIN ANALYZE TRƯỚC khi tạo index
EXPLAIN ANALYZE
SELECT user_id, username, email
FROM users
WHERE email = 'an@gmail.com';

-- (Tùy chọn) chạy query thường để xem kết quả
SELECT user_id, username, email
FROM users
WHERE email = 'an@gmail.com';

-- 3.2) Tạo UNIQUE index theo yêu cầu
CREATE UNIQUE INDEX idx_email ON users(email);

-- 3.3) EXPLAIN ANALYZE SAU khi tạo index
EXPLAIN ANALYZE
SELECT user_id, username, email
FROM users
WHERE email = 'an@gmail.com';

-- (Tùy chọn) kiểm tra index trên users
SHOW INDEX FROM users;

-- 4.1) Xóa composite index trên posts
DROP INDEX idx_created_at_user_id ON posts;

-- 4.2) Xóa unique index trên users
DROP INDEX idx_email ON users;

-- (Tùy chọn) kiểm tra lại sau khi xóa
SHOW INDEX FROM posts;
SHOW INDEX FROM users;
