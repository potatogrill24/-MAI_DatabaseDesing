# Лабораторная работа 6

## Формулировка задания

Оптимизировать запрос контактной информации пассажиров, летевших бизнес-классом, рейсы которых были задержаны более чем на 5 часов. Начать с варианта:

```sql
SELECT t.*
FROM tickets t, ticket_flights tf, flights f
WHERE tf.ticket_no = t.ticket_no
	AND f.flight_id = tf.flight_id
	AND tf.fare_conditions = 'Business'
	AND f.actual_departure > f.scheduled_departure + interval '5 hour';
```

## Файлы и запуск

Используется восстановленная база `demo`. В текущем дампе `ticket_flights` называется **segments**. Команды выполняются из `MAI_DatabaseDesing`:

```bash
# Исходный запрос, настройки, селективность условий и план
sudo -u postgres psql -X -d demo -f lab_06/00_original.sql

# Постоянное создание индексов и сбор статистики
sudo -u postgres psql -X -d demo -f lab_06/01_indexes.sql

# Оптимизированный план и результат запроса
sudo -u postgres psql -X -d demo -f lab_06/02_optimized.sql

# Непустой набор: планы и результаты исходного и оптимизированного запросов
sudo -u postgres psql -X -d demo -f lab_06/03_check_nonempty.sql
