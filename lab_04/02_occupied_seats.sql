\set ON_ERROR_STOP on
\pset pager off
\timing on

-- 2.1. Выбираем занятые места для всех рейсов
\echo '2. Подробная выборка занятых мест для всех рейсов'
EXPLAIN (ANALYZE, BUFFERS, SETTINGS, TIMING OFF)
SELECT
	f.flight_id,
	f.route_no,
	f.scheduled_departure,
	bp.seat_no,
	bp.ticket_no,
	t.passenger_name
FROM bookings.flights f
JOIN bookings.boarding_passes bp
	ON bp.flight_id = f.flight_id
JOIN bookings.tickets t
	ON t.ticket_no = bp.ticket_no;

-- 2.2. В предыдущем плане определяем способ соединения: например, Hash Join
\echo '2. Первые десять строк результата для просмотра'
SELECT
	f.flight_id,
	f.route_no,
	f.scheduled_departure,
	bp.seat_no,
	bp.ticket_no,
	t.passenger_name
FROM bookings.flights f
JOIN bookings.boarding_passes bp
	ON bp.flight_id = f.flight_id
JOIN bookings.tickets t
	ON t.ticket_no = bp.ticket_no
LIMIT 10;

-- 2.3. Оставляем те же соединения, но вместо подробных полей возвращаем COUNT(*)
\echo '2. Только количество строк того же соединения'
EXPLAIN (ANALYZE, BUFFERS, SETTINGS, TIMING OFF)
SELECT count(*) AS occupied_seats
FROM bookings.flights f
JOIN bookings.boarding_passes bp
	ON bp.flight_id = f.flight_id
JOIN bookings.tickets t
	ON t.ticket_no = bp.ticket_no;

-- 2.4. Сравниваем этот план с подробной выборкой
\echo '2. Дополнительно: количество мест без лишних соединений'
EXPLAIN (ANALYZE, BUFFERS, SETTINGS, TIMING OFF)
SELECT count(*) AS occupied_seats
FROM bookings.boarding_passes;

-- Выводим само количество занятых мест, поскольку EXPLAIN печатал только план
SELECT count(*) AS occupied_seats
FROM bookings.boarding_passes;
