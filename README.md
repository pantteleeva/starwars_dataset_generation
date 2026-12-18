# Star Wars: расширение датасета до 50 000 записей

Практическая работа по базам данных. Исходный датасет «Звёздные войны» (260 записей) расширен до 50 000 записей, загружен в PostgreSQL в двух вариантах (с пространственными типами PostGIS и без них) и проверен набором из 10 запросов.

## 1. СУБД и датасет

| | |
|---|---|
| СУБД | PostgreSQL 13.8 (Windows, 64-bit) + PostGIS 3.6.2 |
| Базы данных | `dataset_geo` (тип `geography`, индексы GiST) и `dataset_nogeo` (числовые широта и долгота, индексы B-tree) |
| Датасет | «Звёздные войны» (YAML): персонажи, звездолёты, транспорт, артефакты в 26 населённых пунктах Республики Коми |
| Объём | 50 000 записей: персонажи 25 000, звездолёты 12 500, транспорт 8 654, артефакты 3 846 |
| Seed генерации | **42** |
| Тексты | GigaChat API |

## 2. Структура проекта

```
data/
  records.csv           все 50 000 записей одним файлом
  reference.csv         все справочники одним файлом
ddl/
  geo_schema.sql        таблицы и индексы GEO-базы
  nogeo_schema.sql      таблицы и индексы NOGEO-базы
generator/
  generate.py           генерация датасета
  gigaChat_client.py    клиент GigaChat API
  pools.py              запросы к GigaChat и сбор пулов текстов
  validate.py           проверка данных
  requirements.txt
queries/
  geo/                  запросы 1–10 для GEO
  nogeo/                запросы 1–10 для NOGEO
  measure_runs.py       скрипт замеров
results/
  measurements.csv      все замеры
  summary.csv           min / median / max по каждому запросу
  plans/                планы выполнения запросов
README.md
```

## 3. Развёртывание

Команды выполняются из корня проекта. Нужны PostgreSQL 13+ с PostGIS и Python 3.

1. Создать базы:

```
psql -U postgres -c "CREATE DATABASE dataset_geo"
psql -U postgres -c "CREATE DATABASE dataset_nogeo"
```

2. Создать таблицы и индексы (скрипт GEO сам подключает расширение PostGIS):

```
psql -U postgres -d dataset_geo -f ddl/geo_schema.sql
psql -U postgres -d dataset_nogeo -f ddl/nogeo_schema.sql
```

3. Сгенерировать данные (раздел 6). Генератор создаёт CSV по одной таблице в каталоге `data/tables/`.

4. Загрузить CSV из `data/tables/` в таблицы обеих баз командой `COPY` (или `\copy` в psql), список колонок взять из заголовка файла. Порядок загрузки: `municipal_entity`, `settlement`, справочники (`fraction`, `kind`, `character_class`, `starship_class`, `transport_class`, `manufacturer`, `ers`, `artifact_type`, `weapon`, `lightsaber_color`), затем `character`, `starship`, `transport`, `artifact`, затем `weapon_character`, `weapon_transport`. Пример:

```
\copy public.fraction (id, name) FROM 'data/tables/fraction.csv' WITH (FORMAT csv, HEADER true)
```

5. В GEO-базе заполнить колонку `geom` из широты и долготы в таблицах `settlement`, `character`, `starship`, `transport`, `artifact`:

```
UPDATE public.starship SET geom = ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)::geography;
```

6. Обновить статистику (в GEO после заполнения `geom` нужен `VACUUM FULL`, он убирает раздувание таблиц):

```
psql -U postgres -d dataset_geo -c "VACUUM FULL ANALYZE"
psql -U postgres -d dataset_nogeo -c "VACUUM ANALYZE"
```

## 4. Замеры запросов

```
pip install psycopg2-binary
python queries/measure_runs.py
```

Если для пользователя `postgres` задан пароль, добавить `--password ПАРОЛЬ`. Названия баз по умолчанию `dataset_geo` и `dataset_nogeo`, другие можно указать через `--geo-db` и `--nogeo-db`.

Для каждого запроса выполняются холодный запуск (первое выполнение в новом соединении), 2 прогревочных запуска и 5 замеров. Время берётся из `Execution Time` плана `EXPLAIN ANALYZE`. Кэш операционной системы перед холодным запуском не сбрасывается. Результаты записываются в `results/`, планы запусков в `results/plans/`.

## 5. Настройки PostgreSQL

PostgreSQL 13.8, PostGIS 3.6.2 (GEOS 3.14.1, PROJ 8.2.1). Настройки одинаковы для обеих баз:

| Параметр | Значение |
|---|---|
| shared_buffers | 160 МБ |
| work_mem | 4 МБ |
| maintenance_work_mem | 64 МБ |
| effective_cache_size | около 5 ГБ |
| max_connections | 128 |
| max_parallel_workers_per_gather | 2 |
| random_page_cost | 4 |

## 6. Генерация данных

Исходный файл `starwars.yaml` должен лежать в `data/`.

bash:

```
pip install -r generator/requirements.txt
python generator/generate.py
```