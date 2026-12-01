# Проектирование баз данных

Лабораторные работы на PostgreSQL. [Создание баз и восстановление дампа](database_create/README.md).

| Лабораторная | Содержание |
|---|---|
| [1](lab_01/README.md) | Выборки, группировка, соединения и JSON-документы |
| [2](lab_02/README.md) | Банковские переводы и журнал операций |
| [3](lab_03/README.md) | Транзакции и триггер суммы бронирования |
| [4](lab_04/README.md) | Индексы, курсоры и планы выполнения |
| [5](lab_05/README.md) | Статистика и оценка кардинальности запросов |
| [6](lab_06/README.md) | Оптимизация поиска пассажиров задержанных рейсов |

В каждой директории — SQL-скрипты, инструкции и протоколы выполнения в `results`.

Скачайте дамп «Авиаперевозки» и положите его в `database_create/` под именем `demo-20250901-3m.sql.gz` или `database.sql.gz`. [Скачать дамп](https://edu.postgrespro.ru/demo-20250901-3m.sql.gz)

## Показ всех лабораторных с нуля на macOS

Выполняйте команды по порядку из корня репозитория в одном терминале. Если команда завершилась ошибкой, исправьте её перед переходом к следующей.

**При полном показе пересоздаются `demo`, `simple` и `lab02_bank`.** Перед началом закройте активные подключения к этим базам в `psql`, DBeaver и других клиентах.

### Лабораторная 1. Создание баз и запросы

Если PostgreSQL 17 ещё не установлен, выполните `brew install postgresql@17`.

```zsh
brew services start postgresql@17
export PATH="$(brew --prefix postgresql@17)/bin:$PATH"
psql -X -d postgres -c 'SELECT current_user, version();'
```

Сначала восстановите `demo` через `restore_demo.sh` и создайте `simple`. Проверочный скрипт покажет версию дампа, таблицы `bookings` и контрольные числа для `simple` — **5 поставщиков, 6 деталей, 7 проектов и 25 строк поставок**.

```zsh
bash database_create/restore_demo.sh
psql -X -d postgres -v ON_ERROR_STOP=1 -f database_create/create_simple.sql
psql -X -d postgres -f lab_01/00_check_setup.sql
```

```zsh
psql -X -d demo   -f lab_01/01_airlines.sql
psql -X -d simple -f lab_01/02_details.sql
psql -X -d simple -f lab_01/03_double_project_1.sql
psql -X -d simple -f lab_01/04_projects_json.sql
```

### Лабораторная 2. Банковские переводы и журнал

```zsh
psql -X -d postgres   -c 'DROP DATABASE IF EXISTS lab02_bank;'
psql -X -d postgres   -f lab_02/00_create_database.sql
psql -X -d lab02_bank -f lab_02/01_transfer_original.sql
psql -X -d lab02_bank -f lab_02/02_transfer_logged.sql
psql -X -d lab02_bank -f lab_02/03_check.sql
```

### Лабораторная 3. Транзакции и триггер

```zsh
psql -X -d demo -f lab_03/00_total_amount_trigger.sql
psql -X -d demo -f lab_03/01_create_booking.sql
psql -X -d demo -f lab_03/02_check.sql
```

### Лабораторная 4. Индексы, курсоры и планы запросов

```zsh
psql -X -d demo -f lab_04/00_prepare.sql
psql -X -d demo -f lab_04/01_index_and_cursor.sql
psql -X -d demo -f lab_04/02_occupied_seats.sql
psql -X -d demo -f lab_04/03_max_booking.sql
```

### Лабораторная 5. Статистика и оценка числа строк

```zsh
psql -X -d demo -f lab_05/00_index_and_statistics.sql
psql -X -d demo -f lab_05/01_query_plans.sql
psql -X -d demo -f lab_05/02_cardinality.sql
```

### Лабораторная 6. Оптимизация запроса

Выполните `04_check_nonempty.sql` перед постоянным созданием индексов. Исходный запрос на дампе возвращает 0 строк. Проверочный сценарий показывает 3 строки на временных данных и откатывает изменения

```zsh
psql -X -d demo -f lab_06/00_original.sql
psql -X -d demo -f lab_06/04_check_nonempty.sql
psql -X -d demo -f lab_06/01_indexes.sql
psql -X -d demo -f lab_06/02_optimized.sql
psql -X -d demo -f lab_06/03_check.sql
```
