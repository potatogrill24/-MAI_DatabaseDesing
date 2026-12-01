\set ON_ERROR_STOP on
\pset pager off

-- Подготовка к пунктам 1–3: фиксируем версию сервера и учебного дампа
SELECT version() AS postgres_version;
SELECT bookings.version() AS demo_version;

-- Смотрим лимиты памяти, настройки параллелизма и исходную долю чтения курсора
SELECT name, setting, unit
FROM pg_settings
WHERE name IN (
	'work_mem',
	'hash_mem_multiplier',
	'maintenance_work_mem',
	'max_parallel_maintenance_workers',
	'max_parallel_workers_per_gather',
	'cursor_tuple_fraction',
	'random_page_cost'
)
ORDER BY name;

-- Собираем актуальную статистику, чтобы планировщик оценивал размер таблиц
-- Это самостоятельная команда ANALYZE, а не выполнение запроса с EXPLAIN ANALYZE
ANALYZE bookings.seats, bookings.tickets, bookings.flights,
	bookings.boarding_passes, bookings.bookings;

-- Проверяем оценки количества строк и размеры таблиц, используемых в заданиях
-- estimated_rows — статистическая оценка, а не точный результат COUNT(*)
SELECT
	relname AS table_name,
	reltuples::bigint AS estimated_rows,
	pg_size_pretty(pg_relation_size(oid)) AS table_size
FROM pg_class
WHERE oid IN (
	'bookings.seats'::regclass,
	'bookings.tickets'::regclass,
	'bookings.flights'::regclass,
	'bookings.boarding_passes'::regclass,
	'bookings.bookings'::regclass
)
ORDER BY relname;

-- Перед сравнением планов проверяем, какие индексы уже существуют
-- При повторном запуске ранее созданный индекс может использоваться уже в плане «до»
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'bookings'
	AND tablename IN ('seats', 'tickets', 'bookings')
ORDER BY tablename, indexname;
