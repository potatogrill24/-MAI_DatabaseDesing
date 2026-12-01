\set ON_ERROR_STOP on
\pset pager off
\timing on

-- Подготовка к п. 1: открываем транзакцию для локальных настроек журналирования
BEGIN;

SELECT
	rolsuper
		OR has_parameter_privilege(CURRENT_USER, 'log_temp_files', 'SET') AS can_log_temp
FROM pg_roles
WHERE rolname = CURRENT_USER
\gset

\if :can_log_temp
SET LOCAL log_temp_files = 0;
SET LOCAL client_min_messages = 'log';
\else
\echo 'Нет права на log_temp_files: для проверки временных файлов нужен журнал администратора.'
\endif

-- 1.1. Создаем один составной индекс по имени и идентификатору пассажира
\echo '1. Построение составного индекса по имени и идентификатору пассажира'
SHOW maintenance_work_mem;

CREATE INDEX IF NOT EXISTS lab04_tickets_name_id_idx
	ON bookings.tickets (passenger_name, passenger_id);

-- 1.2. Ищем в выводе CREATE INDEX сообщения LOG: temporary file
COMMIT;

BEGIN;
-- 1.3. Смотрим исходную настройку и план всех мест в порядке кодов самолетов
\echo '1. Исходный план запроса в виде курсора'
SHOW cursor_tuple_fraction;

EXPLAIN (COSTS, SETTINGS)
DECLARE seats_initial CURSOR FOR
	SELECT *
	FROM bookings.seats
	ORDER BY airplane_code;

-- 1.4. Уменьшаем текущий cursor_tuple_fraction ровно в десять раз
\echo '1. Уменьшаем текущую долю в десять раз'
SELECT set_config(
	'cursor_tuple_fraction',
	(current_setting('cursor_tuple_fraction')::numeric / 10)::text,
	TRUE
);

-- 1.5. Повторяем тот же запрос и сравниваем узлы плана с исходными
EXPLAIN (COSTS, SETTINGS)
DECLARE seats_reduced CURSOR FOR
	SELECT *
	FROM bookings.seats
	ORDER BY airplane_code;

-- Дополнительно показываем реальную работу курсора: объявление, чтение, закрытие
DECLARE seats_demo CURSOR FOR
	SELECT *
	FROM bookings.seats
	ORDER BY airplane_code;

-- Читаем следующую порцию из десяти строк и освобождаем курсор
FETCH FORWARD 10 FROM seats_demo;
CLOSE seats_demo;

-- Завершаем опыт: локальный cursor_tuple_fraction возвращается к исходному значению
COMMIT;
