\set QUIET on
\set ON_ERROR_STOP on
\pset pager off

-- Тестовые данные и созданные здесь индексы отменяются в конце
BEGIN;
SET LOCAL client_min_messages = warning;

-- Один рейс с задержкой на 6 часов; остальные сведения берем у существующего рейса
INSERT INTO bookings.flights (
	flight_id, route_no, status,
	scheduled_departure, scheduled_arrival, actual_departure, actual_arrival
)
OVERRIDING SYSTEM VALUE
SELECT
	-600001, route_no, 'Arrived',
	scheduled_departure + interval '1 second',
	scheduled_arrival + interval '1 second',
	scheduled_departure + interval '6 hour 1 second',
	scheduled_arrival + interval '6 hour 1 second'
FROM bookings.flights
ORDER BY flight_id
LIMIT 1;

INSERT INTO bookings.bookings (book_ref, book_date, total_amount)
SELECT 'LAB006', scheduled_departure - interval '1 day', 0
FROM bookings.flights
WHERE flight_id = -600001;

-- На одном рейсе два пассажира: Business подходит, Economy не подходит
INSERT INTO bookings.tickets (
	ticket_no, book_ref, passenger_id, passenger_name, outbound
)
VALUES
	('9996000000001', 'LAB006', 'LAB06 P1', 'TEST BUSINESS', TRUE),
	('9996000000002', 'LAB006', 'LAB06 P2', 'TEST ECONOMY', TRUE);

INSERT INTO bookings.segments (ticket_no, flight_id, fare_conditions, price)
VALUES
	('9996000000001', -600001, 'Business', 100),
	('9996000000002', -600001, 'Economy', 100);

-- Согласуем сумму бронирования, в том числе при установленном триггере лабы 3
UPDATE bookings.bookings
SET total_amount = 200
WHERE book_ref = 'LAB006';

ANALYZE bookings.flights, bookings.segments, bookings.tickets;

\echo '1. Исходный запрос: план и время'
EXPLAIN (ANALYZE, BUFFERS OFF, COSTS OFF, TIMING OFF)
SELECT t.*
FROM bookings.tickets t, bookings.segments tf, bookings.flights f
WHERE tf.ticket_no = t.ticket_no
	AND f.flight_id = tf.flight_id
	AND tf.fare_conditions = 'Business'
	AND f.actual_departure > f.scheduled_departure + interval '5 hour';

\echo 'Результат исходного запроса'
SELECT t.*
FROM bookings.tickets t, bookings.segments tf, bookings.flights f
WHERE tf.ticket_no = t.ticket_no
	AND f.flight_id = tf.flight_id
	AND tf.fare_conditions = 'Business'
	AND f.actual_departure > f.scheduled_departure + interval '5 hour';

-- Индексы из 01_indexes.sql; уже существующие индексы сохраняются.
CREATE INDEX IF NOT EXISTS lab06_flight_delay_idx
	ON bookings.flights ((actual_departure - scheduled_departure))
	INCLUDE (flight_id);

CREATE INDEX IF NOT EXISTS lab06_business_segments_idx
	ON bookings.segments (flight_id, ticket_no)
	WHERE fare_conditions = 'Business';

ANALYZE bookings.flights, bookings.segments;

\echo '2. Оптимизированный запрос: план и время'
EXPLAIN (ANALYZE, BUFFERS OFF, COSTS OFF, TIMING OFF)
SELECT t.*
FROM bookings.flights f
JOIN bookings.segments s
	ON s.flight_id = f.flight_id
	AND s.fare_conditions = 'Business'
JOIN bookings.tickets t
	ON t.ticket_no = s.ticket_no
WHERE f.actual_departure - f.scheduled_departure > interval '5 hour';

\echo 'Результат оптимизированного запроса'
SELECT t.*
FROM bookings.flights f
JOIN bookings.segments s
	ON s.flight_id = f.flight_id
	AND s.fare_conditions = 'Business'
JOIN bookings.tickets t
	ON t.ticket_no = s.ticket_no
WHERE f.actual_departure - f.scheduled_departure > interval '5 hour';

ROLLBACK;
\echo 'Тестовые данные отменены (ROLLBACK).'
