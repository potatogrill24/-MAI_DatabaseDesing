\set QUIET on
\set ON_ERROR_STOP on
\pset pager off
\timing on

-- Индекс хранящий рейсы по величине задержки
CREATE INDEX IF NOT EXISTS lab06_flight_delay_idx
	ON bookings.flights ((actual_departure - scheduled_departure))
	INCLUDE (flight_id);

-- Индекс хранит только бизнес-сегменты; первый ключ нужен для поиска по рейсу.
CREATE INDEX IF NOT EXISTS lab06_business_segments_idx
	ON bookings.segments (flight_id, ticket_no)
	WHERE fare_conditions = 'Business';

-- В том числе собирается статистика индексируемого выражения задержки.
ANALYZE bookings.flights, bookings.segments;