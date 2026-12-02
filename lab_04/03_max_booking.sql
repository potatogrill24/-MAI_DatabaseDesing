\set QUIET on
\set ON_ERROR_STOP on
\pset pager off
\timing on

-- 3.1. Запрашиваем максимальную сумму и смотрим план до создания индекса
\echo '3. Максимальная сумма: план до создания индекса'
EXPLAIN (ANALYZE, BUFFERS, SETTINGS, TIMING OFF)
SELECT max(total_amount) AS max_total_amount
FROM bookings.bookings;

-- 3.2. Оцениваем предыдущий метод доступа
-- 3.3. Создаем B-tree, упорядочивающий суммы бронирований
\echo '3. Создание индекса по сумме бронирования'
CREATE INDEX IF NOT EXISTS lab04_bookings_total_amount_idx
	ON bookings.bookings (total_amount);

-- 3.4. Повторяем тот же MAX и сравниваем способ доступа

\echo '3. Максимальная сумма: план после создания индекса'
EXPLAIN (ANALYZE, BUFFERS, SETTINGS, TIMING OFF)
SELECT max(total_amount) AS max_total_amount
FROM bookings.bookings;

-- Выводим максимальную сумму, поскольку EXPLAIN печатал только план
SELECT max(total_amount) AS max_total_amount
FROM bookings.bookings;