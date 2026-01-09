
USE social_network_pro;

EXPLAIN ANALYZE
SELECT
  u.user_id,
  u.username,
  u.hometown,
  p.post_id,
  p.content
FROM users u
JOIN posts p
  ON p.user_id = u.user_id
WHERE u.hometown = 'Hà Nội'
ORDER BY u.username DESC
LIMIT 10;

-- (Tuỳ chọn) chạy query thật để xem kết quả
SELECT
  u.user_id,
  u.username,
  u.hometown,
  p.post_id,
  p.content
FROM users u
JOIN posts p
  ON p.user_id = u.user_id
WHERE u.hometown = 'Hà Nội'
ORDER BY u.username DESC
LIMIT 10;

-- =====================================================
-- (B) TẠO INDEX idx_hometown TRÊN users(hometown)
-- (Có xử lý: nếu index đã tồn tại thì xóa trước để tránh lỗi)
-- =====================================================

SET @db := DATABASE();
SET @exists_idx :=
(
  SELECT COUNT(*)
  FROM information_schema.statistics
  WHERE table_schema = @db
    AND table_name = 'users'
    AND index_name = 'idx_hometown'
);

SET @sql_drop := IF(@exists_idx > 0, 'DROP INDEX idx_hometown ON users', 'SELECT 1');
PREPARE stmt_drop FROM @sql_drop;
EXECUTE stmt_drop;
DEALLOCATE PREPARE stmt_drop;

-- Tạo index theo yêu cầu
CREATE INDEX idx_hometown ON users(hometown);

-- Kiểm tra index (tuỳ chọn)
SHOW INDEX FROM users;

-- =====================================================
-- (C) EXPLAIN ANALYZE SAU KHI CÓ INDEX idx_hometown
-- =====================================================
EXPLAIN ANALYZE
SELECT
  u.user_id,
  u.username,
  u.hometown,
  p.post_id,
  p.content
FROM users u
JOIN posts p
  ON p.user_id = u.user_id
WHERE u.hometown = 'Hà Nội'
ORDER BY u.username DESC
LIMIT 10;

-- (Tuỳ chọn) chạy lại query thật
SELECT
  u.user_id,
  u.username,
  u.hometown,
  p.post_id,
  p.content
FROM users u
JOIN posts p
  ON p.user_id = u.user_id
WHERE u.hometown = 'Hà Nội'
ORDER BY u.username DESC
LIMIT 10;
