# Домашнее задание 1 по системам баз данных

## 1. Удержание покупателей

М0 — месяц первого неотменённого заказа, М1 — следующий месяц. Для каждого месяца считаю, какой процент клиентов исходной когорты совершил хотя бы одну покупку.

| Когорта | Клиентов | М0 | М1 | М2 | М3 | М4 | М5 | М6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Январь | 2 905 | 100,0 | 68,4 | 43,6 | 27,4 | 18,8 | 11,9 | 9,0 |
| Февраль | 4 076 | 100,0 | 69,0 | 44,9 | 32,3 | 21,7 | 15,4 | 11,0 |
| Март | 4 995 | 100,0 | 66,2 | 46,2 | 31,3 | 22,6 | 16,0 | 10,5 |
| Апрель | 5 444 | 100,0 | 66,8 | 44,1 | 31,6 | 23,0 | 16,6 | 11,4 |
| Май | 5 913 | 100,0 | 65,7 | 45,1 | 31,5 | 22,8 | 15,9 | 11,9 |
| Июнь | 3 300 | 100,0 | 64,2 | 46,7 | 33,9 | 25,4 | 18,9 | 14,2 |
| Июль | 2 391 | 100,0 | 61,4 | 43,6 | 31,2 | 23,9 | 17,9 |  |
| Август | 2 072 | 100,0 | 59,9 | 45,5 | 32,8 | 26,0 |  |  |
| Сентябрь | 2 024 | 100,0 | 64,1 | 44,3 | 30,3 |  |  |  |
| Октябрь | 1 958 | 100,0 | 64,4 | 43,6 |  |  |  |  |
| Ноябрь | 1 883 | 100,0 | 64,1 |  |  |  |  |  |
| Декабрь | 1 916 | 100,0 |  |  |  |  |  |  |

**Удержание в М1** в целом снижалось с 68,4 % в январской когорте до 59,9 % в августовской. Осенью оно восстановилось до 64,1–64,4 %.

У весенних когорт среднее за М1 выше, чем у осенних (66,2 % против 64,2 %). Для вывода о долгосрочном удержании данных мало. Например, из осенних когорт только у сентябрьской известен М3.

**Пустая ячейка** (`NULL`) означает, что месяц выходит за пределы 2024 года. Ноль означал бы, что никто не вернулся. Среднее М3 по девяти когортам равно **31,4 %**. Если подставить три нуля, та же сумма разделится на 12 и среднее упадёт до **23,5 %**.

## 2. Воронка

### 2а. Октябрь — декабрь 2024 года

На каждом шаге учитываю клиента один раз за период. Число клиентов на предыдущем шаге получаю через `lag`, на первом — через `first_value`.

| Шаг | Событие | Клиентов | К предыдущему, % | К первому, % |
| ---: | --- | ---: | ---: | ---: |
| 1 | `view` | 47 917 | — | 100,00 |
| 2 | `cart` | 43 226 | 90,21 | 90,21 |
| 3 | `order` | 33 673 | 77,90 | 70,27 |

### 2б. Воронка по неделям

П — просмотр, К — корзина, З — заказ.

| Начало недели | Дней | Просмотр | Корзина | Заказ | П → К, % | К → З, % | П → З, % |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 30.09.2024 | 6 | 19 097 | 7 713 | 4 029 | 40,39 | 52,24 | 21,10 |
| 07.10.2024 | 7 | 21 430 | 8 920 | 4 831 | 41,62 | 54,16 | 22,54 |
| 14.10.2024 | 7 | 21 227 | 8 665 | 4 622 | 40,82 | 53,34 | 21,77 |
| 21.10.2024 | 7 | 21 247 | 8 798 | 4 647 | 41,41 | 52,82 | 21,87 |
| 28.10.2024 | 7 | 21 194 | 8 765 | 4 682 | 41,36 | 53,42 | 22,09 |
| 04.11.2024 | 7 | 21 260 | 8 802 | 4 751 | 41,40 | 53,98 | 22,35 |
| 11.11.2024 | 7 | 21 597 | 8 901 | 4 782 | 41,21 | 53,72 | 22,14 |
| 18.11.2024 | 7 | 21 241 | 8 815 | 4 714 | 41,50 | 53,48 | 22,19 |
| 25.11.2024 | 7 | 21 382 | 8 789 | 4 585 | 41,10 | 52,17 | 21,44 |
| 02.12.2024 | 7 | 21 271 | 8 746 | 4 708 | 41,12 | 53,83 | 22,13 |
| 09.12.2024 | 7 | 21 203 | 8 823 | 4 752 | 41,61 | 53,86 | 22,41 |
| 16.12.2024 | 7 | 21 194 | 8 723 | 4 640 | 41,16 | 53,19 | 21,89 |
| 23.12.2024 | 7 | 21 238 | 8 817 | 4 764 | 41,52 | 54,03 | 22,43 |
| 30.12.2024 | 2 | 7 782 | 2 706 | 1 391 | 34,77 | 51,40 | 17,87 |

**Минимальная конверсия из просмотра в корзину — 34,77 % за 30–31 декабря.** Журнал охватывает период с 1 октября по 31 декабря. Поэтому в первой неделе шесть дней (1–6 октября), в последней — два. Сравнивать их с полными неделями некорректно, поскольку у клиентов было меньше времени на повторные визиты.

За квартал конверсия составила **90,21 %** при недельном максимуме **41,62 %**. Клиент, который смотрел товары каждую неделю, а добавил товар в корзину один раз, попадёт в знаменатель каждой недельной конверсии и в числитель только одной. За квартал он учитывается по одному разу на обоих шагах.

## 3. Выручка

### 3а. Выручка по дням

В расчёт входят все 366 дней, включая дни без заказов. В начале января среднее считаю по доступным дням.

| Дата | За день, ₽ | Среднее за 7 дней, ₽ | С начала месяца, ₽ |
| --- | ---: | ---: | ---: |
| 01.01.2024 | 815 720,00 | 815 720,00 | 815 720,00 |
| 14.06.2024 | 28 704 960,00 | 32 315 937,14 | 474 820 420,00 |
| 15.06.2024 | 0,00 | 27 545 308,57 | 474 820 420,00 |
| 16.06.2024 | 64 464 090,00 | 32 375 538,57 | 539 284 510,00 |
| 21.06.2024 | 30 966 570,00 | 31 369 641,43 | 694 407 910,00 |
| 30.06.2024 | 29 039 190,00 | 29 045 884,29 | 959 234 510,00 |
| 31.12.2024 | 18 501 730,00 | 16 319 862,86 | 531 046 580,00 |

Из-за сбоя заказы за **15 июня** перенесли на **16 июня**. Отсюда нулевая выручка 15-го и скачок на следующий день.

Без календаря в окно из семи строк за 21 июня вместо 15 июня попало бы 14-е. Среднее выросло бы с 31 369 641,43 до **35 470 350,00 ₽**. Разница составила бы 28 704 960 / 7 ≈ 4 100 708,57 ₽.

### 3б. Три категории с наибольшей выручкой

Долю считаю от общей выручки всех восьми категорий за месяц. Для января нет данных за предыдущий месяц.

| Месяц | Место | Категория | Выручка, ₽ | Доля, % | К прошлому месяцу, % |
| --- | ---: | --- | ---: | ---: | ---: |
| Январь | 1 | Электроника | 196 863 590 | 60,60 | — |
| Январь | 2 | Спорт | 45 765 860 | 14,09 | — |
| Январь | 3 | Дом | 26 143 170 | 8,05 | — |
| Февраль | 1 | Электроника | 379 213 640 | 61,11 | 92,63 |
| Февраль | 2 | Спорт | 84 302 200 | 13,59 | 84,20 |
| Февраль | 3 | Дом | 51 286 970 | 8,27 | 96,18 |
| Март | 1 | Электроника | 535 089 810 | 60,80 | 41,11 |
| Март | 2 | Спорт | 120 991 130 | 13,75 | 43,52 |
| Март | 3 | Дом | 74 137 290 | 8,42 | 44,55 |
| Апрель | 1 | Электроника | 642 259 660 | 61,52 | 20,03 |
| Апрель | 2 | Спорт | 142 582 640 | 13,66 | 17,85 |
| Апрель | 3 | Дом | 85 307 570 | 8,17 | 15,07 |
| Май | 1 | Электроника | 733 772 820 | 60,98 | 14,25 |
| Май | 2 | Спорт | 163 818 260 | 13,61 | 14,89 |
| Май | 3 | Дом | 102 171 510 | 8,49 | 19,77 |
| Июнь | 1 | Электроника | 587 879 980 | 61,29 | -19,88 |
| Июнь | 2 | Спорт | 129 016 440 | 13,45 | -21,24 |
| Июнь | 3 | Дом | 79 728 180 | 8,31 | -21,97 |
| Июль | 1 | Электроника | 482 144 480 | 61,26 | -17,99 |
| Июль | 2 | Спорт | 105 885 620 | 13,45 | -17,93 |
| Июль | 3 | Дом | 65 626 010 | 8,34 | -17,69 |
| Август | 1 | Электроника | 407 255 560 | 61,02 | -15,53 |
| Август | 2 | Спорт | 89 823 320 | 13,46 | -15,17 |
| Август | 3 | Дом | 54 733 580 | 8,20 | -16,60 |
| Сентябрь | 1 | Электроника | 371 324 800 | 61,33 | -8,82 |
| Сентябрь | 2 | Спорт | 80 680 990 | 13,32 | -10,18 |
| Сентябрь | 3 | Дом | 50 523 350 | 8,34 | -7,69 |
| Октябрь | 1 | Электроника | 346 663 790 | 60,54 | -6,64 |
| Октябрь | 2 | Спорт | 78 310 850 | 13,68 | -2,94 |
| Октябрь | 3 | Дом | 48 331 220 | 8,44 | -4,34 |
| Ноябрь | 1 | Электроника | 313 657 850 | 60,18 | -9,52 |
| Ноябрь | 2 | Спорт | 69 527 260 | 13,34 | -11,22 |
| Ноябрь | 3 | Дом | 46 620 160 | 8,95 | -3,54 |
| Декабрь | 1 | Электроника | 330 500 500 | 62,24 | 5,37 |
| Декабрь | 2 | Спорт | 70 060 460 | 13,19 | 0,77 |
| Декабрь | 3 | Дом | 42 712 500 | 8,04 | -8,38 |

Здесь тройка лидеров весь год одна и та же. Если бы категория выбыла из тройки в апреле и вернулась в мае, после фильтрации `lag` сравнил бы май с мартом. Поэтому изменение считаю до отбора первых трёх мест.

## 4. Оптимизация запросов

Проверка в PostgreSQL 16.15 показала, что результаты каждого запроса до и после оптимизации совпадают. В таблице приведены `Execution Time` и обращения к страницам по верхнему узлу плана. `shared hit` означает попадание в кэш PostgreSQL, `shared read` — загрузку страницы в него. Полные планы даны в приложении.

| Запрос | План | Время, мс | В кэше | Загружено | Всего обращений |
| --- | --- | ---: | ---: | ---: | ---: |
| 4.1 | До | 35,882 | 13 180 | 3 072 | 16 252 |
| 4.1 | После | 3,095 | 1 | 95 | 96 |
| 4.2 | До | 23,962 | 13 249 | 3 001 | 16 250 |
| 4.2 | После | 0,047 | 3 | 4 | 7 |
| 4.3 | До | 9,214 | 580 | 25 | 605 |
| 4.3 | После | 0,019 | 0 | 4 | 4 |

### 4.1. События за 10 декабря

Из-за преобразования `created_at::date` обычный индекс по `created_at` не даёт сразу выбрать нужные сутки. `Parallel Seq Scan` проверяет всю таблицу и отбрасывает в среднем 725 419 строк на процесс. После сортировки и подсчёта по типам `Gather Merge` объединяет частичные результаты, а `Finalize GroupAggregate` выдаёт три строки.

В новом запросе задаю диапазон по `created_at` с начала 10 декабря до начала 11 декабря, исключая верхнюю границу. В индекс по времени добавлен `event_type` через `INCLUDE`. В этом запуске `Index Only Scan` выбрал 23 816 событий без чтения строк таблицы (`Heap Fetches: 0`), а `HashAggregate` сгруппировал их по типу.

### 4.2. Последние 20 действий клиента 777

До оптимизации `Parallel Seq Scan` просматривал всю таблицу. Каждый процесс отбирал последние события через `top-N heapsort`, затем `Gather Merge` объединял результаты и `Limit` оставлял 20 строк.

Индекс только по `customer_id` помог бы найти события клиента, но их пришлось бы сортировать. В индексе `(customer_id, created_at)` события клиента уже упорядочены по времени. `Index Scan Backward` читает их с конца, а `Limit` останавливает чтение после 20 строк.

### 4.3. Поиск по электронной почте

Обычный индекс хранит исходные адреса. Для проверки `lower(email)` пришлось просмотреть 50 000 строк и отбросить 49 999 (`Seq Scan`). С индексом по `lower(email)` условие перешло в `Index Cond`, и `Index Scan` сразу нашёл клиента 4242.

## 5. Хранение событий

### 5а. Объём таблицы

50 млн событий по 120 байт дают 6 ГБ в сутки. За 13 месяцев (около 395 суток) накопится 19,75 млрд строк, или **2,37 ТБ без индексов**.

### 5б. Ключ и шаг партиционирования

Выбираю `RANGE (created_at)` с шагом в сутки по московскому времени. Для воронки за семь полных дней нужны семь партиций, для истории клиента за 30 полных дней — 30. По истечении 13 месяцев партицию за день можно удалить целиком.

При часовом шаге для недельного отчёта придётся открыть 168 партиций. При месячном шаге партиций меньше, но граница срока хранения обычно проходит внутри месяца. Тогда старые строки придётся удалять отдельно.

### 5в. Индексы

Для истории клиента подходит B-tree по `(customer_id, created_at)`. Он позволяет найти клиента и сразу ограничить период. Отдельный индекс по `customer_id` дублировал бы начало составного.

Для воронки нужны все события выбранных суток, поэтому индексы по времени и типу события мало помогут. Удаление целой партиции тоже обходится без них. Лишние индексы занимают место и замедляют вставку.

### 5г. Проверка на учебной базе

В `events_part` все 2 200 074 события распределены по трём месячным партициям. Первичный ключ `(created_at, event_id)` включает столбец партиционирования. Для истории клиента добавлен индекс `(customer_id, created_at)`.

Для каждого запроса результаты на `events` и `events_part` совпали. На `events` остались индексы из задачи 4.

| Запрос | Таблица | Время, мс | В кэше | Загружено | Всего обращений |
| --- | --- | ---: | ---: | ---: | ---: |
| Воронка | `events` | 130,787 | 5 | 14 866 | 14 871 |
| Воронка | `events_part` | 87,033 | 3 | 6 268 | 6 271 |
| История | `events` | 0,072 | 6 | 8 | 14 |
| История | `events_part` | 0,050 | 5 | 12 | 17 |

**Воронка за 25–31 декабря.** В плане осталась только `events_dec`. Число страниц таблицы в `Bitmap Heap Scan` сократилось с 14 222 до 5 433.

**История клиента 777 с 15 ноября по 14 декабря.** `Append` объединил по 25 строк из `events_nov` и `events_dec`. Октябрь исключён. Поиск по двум индексам потребовал чуть больше обращений к страницам. По одному столь короткому замеру судить об ускорении нельзя.

**Удаление октября.** Время измерено через `clock_timestamp()` без учёта отката. Обе операции выполнены в отдельных транзакциях с `ROLLBACK`.

| Способ | Время, мс |
| --- | ---: |
| `DELETE` за октябрь | 179,414 |
| `DETACH PARTITION` и `DROP TABLE` вместе | 7,268 |

`DELETE` обработал 741 512 строк по одной. Удалить месяц целиком через `DETACH` и `DROP` удалось примерно в 25 раз быстрее. Обычный `DETACH PARTITION` требует исключительной блокировки родительской таблицы.

## Приложение. Планы выполнения запросов

### 4.1. События за 10 декабря

**До**

```text
Finalize GroupAggregate  (cost=31207.18..31242.34 rows=3 width=13) (actual time=34.545..35.866 rows=3 loops=1)
  Group Key: event_type
  Buffers: shared hit=13180 read=3072
  ->  Gather Merge  (cost=31207.18..31242.28 rows=6 width=13) (actual time=34.518..35.862 rows=9 loops=1)
        Workers Planned: 2
        Workers Launched: 2
        Buffers: shared hit=13180 read=3072
        ->  Partial GroupAggregate  (cost=30207.16..30241.56 rows=3 width=13) (actual time=28.759..29.231 rows=3 loops=3)
              Group Key: event_type
              Buffers: shared hit=13180 read=3072
              ->  Sort  (cost=30207.16..30218.61 rows=4583 width=5) (actual time=28.728..28.916 rows=7939 loops=3)
                    Sort Key: event_type
                    Sort Method: quicksort  Memory: 535kB
                    Buffers: shared hit=13180 read=3072
                    Worker 0:  Sort Method: quicksort  Memory: 304kB
                    Worker 1:  Sort Method: quicksort  Memory: 302kB
                    ->  Parallel Seq Scan on events  (cost=0.00..29928.46 rows=4583 width=5) (actual time=0.105..28.272 rows=7939 loops=3)
                          Filter: ((created_at)::date = '2024-12-10'::date)
                          Rows Removed by Filter: 725419
                          Buffers: shared hit=13106 read=3072
Planning:
  Buffers: shared hit=3
Planning Time: 0.062 ms
Execution Time: 35.882 ms
```

**После**

```text
HashAggregate  (cost=922.30..922.33 rows=3 width=13) (actual time=3.071..3.072 rows=3 loops=1)
  Group Key: event_type
  Batches: 1  Memory Usage: 24kB
  Buffers: shared hit=1 read=95
  ->  Index Only Scan using events_time_idx on events  (cost=0.43..808.33 rows=22795 width=5) (actual time=0.027..1.581 rows=23816 loops=1)
        Index Cond: ((created_at >= '2024-12-10 00:00:00'::timestamp without time zone) AND (created_at < '2024-12-11 00:00:00'::timestamp without time zone))
        Heap Fetches: 0
        Buffers: shared hit=1 read=95
Planning:
  Buffers: shared hit=21 read=1
Planning Time: 0.186 ms
Execution Time: 3.095 ms
```

### 4.2. Последние 20 действий клиента

**До**

```text
Limit  (cost=28637.26..28639.60 rows=20 width=25) (actual time=22.594..23.950 rows=20 loops=1)
  Buffers: shared hit=13249 read=3001 written=34
  ->  Gather Merge  (cost=28637.26..28642.63 rows=46 width=25) (actual time=22.593..23.948 rows=20 loops=1)
        Workers Planned: 2
        Workers Launched: 2
        Buffers: shared hit=13249 read=3001 written=34
        ->  Sort  (cost=27637.24..27637.30 rows=23 width=25) (actual time=17.629..17.630 rows=16 loops=3)
              Sort Key: created_at DESC
              Sort Method: top-N heapsort  Memory: 26kB
              Buffers: shared hit=13249 read=3001 written=34
              Worker 0:  Sort Method: top-N heapsort  Memory: 27kB
              Worker 1:  Sort Method: top-N heapsort  Memory: 27kB
              ->  Parallel Seq Scan on events  (cost=0.00..27636.72 rows=23 width=25) (actual time=2.445..17.603 rows=50 loops=3)
                    Filter: (customer_id = 777)
                    Rows Removed by Filter: 733308
                    Buffers: shared hit=13177 read=3001 written=34
Planning:
  Buffers: shared hit=19
Planning Time: 0.066 ms
Execution Time: 23.962 ms
```

**После**

```text
Limit  (cost=0.43..82.20 rows=20 width=25) (actual time=0.032..0.037 rows=20 loops=1)
  Buffers: shared hit=3 read=4
  ->  Index Scan Backward using events_customer_time_idx on events  (cost=0.43..229.40 rows=56 width=25) (actual time=0.031..0.036 rows=20 loops=1)
        Index Cond: (customer_id = 777)
        Buffers: shared hit=3 read=4
Planning:
  Buffers: shared hit=18 read=1
Planning Time: 0.100 ms
Execution Time: 0.047 ms
```

### 4.3. Поиск по электронной почте

**До**

```text
Seq Scan on customers  (cost=0.00..1355.00 rows=250 width=67) (actual time=0.867..9.209 rows=1 loops=1)
  Filter: (lower(email) = 'user4242@example.com'::text)
  Rows Removed by Filter: 49999
  Buffers: shared hit=580 read=25
Planning:
  Buffers: shared hit=48 read=4 dirtied=2
Planning Time: 0.111 ms
Execution Time: 9.214 ms
```

**После**

```text
Index Scan using customers_lower_email_idx on customers  (cost=0.41..8.43 rows=1 width=67) (actual time=0.014..0.014 rows=1 loops=1)
  Index Cond: (lower(email) = 'user4242@example.com'::text)
  Buffers: shared read=4
Planning:
  Buffers: shared hit=22 read=1
Planning Time: 0.048 ms
Execution Time: 0.019 ms
```

### 5г. Воронка по дням

**Исходная таблица events**

```text
Subquery Scan on daily  (cost=41162.07..54091.79 rows=165802 width=124) (actual time=114.121..130.618 rows=7 loops=1)
  Buffers: shared hit=5 read=14866 written=10777, temp read=473 written=475
  ->  GroupAggregate  (cost=41162.07..46630.70 rows=165802 width=28) (actual time=114.115..130.606 rows=7 loops=1)
        Group Key: ((events.created_at)::date)
        Buffers: shared hit=5 read=14866 written=10777, temp read=473 written=475
        ->  Sort  (cost=41162.07..41586.58 rows=169805 width=13) (actual time=111.305..119.549 rows=167710 loops=1)
              Sort Key: ((events.created_at)::date), events.customer_id
              Sort Method: external merge  Disk: 3784kB
              Buffers: shared hit=5 read=14866 written=10777, temp read=473 written=475
              ->  Bitmap Heap Scan on events  (cost=4356.93..23506.52 rows=169805 width=13) (actual time=11.280..79.165 rows=167710 loops=1)
                    Recheck Cond: ((created_at >= '2024-12-25'::date) AND (created_at < '2025-01-01'::date))
                    Heap Blocks: exact=14222
                    Buffers: shared hit=5 read=14866 written=10777
                    ->  Bitmap Index Scan on events_time_idx  (cost=0.00..4314.48 rows=169805 width=0) (actual time=10.208..10.208 rows=167710 loops=1)
                          Index Cond: ((created_at >= '2024-12-25'::date) AND (created_at < '2025-01-01'::date))
                          Buffers: shared hit=5 read=644 written=633
Planning:
  Buffers: shared read=4
Planning Time: 0.151 ms
Execution Time: 130.787 ms
```

**Партиционированная таблица events_part**

```text
Subquery Scan on daily  (cost=30931.21..40875.86 rows=114500 width=124) (actual time=70.684..86.882 rows=7 loops=1)
  Buffers: shared hit=3 read=6268 written=5116, temp read=473 written=475
  ->  GroupAggregate  (cost=30931.21..35723.36 rows=114500 width=28) (actual time=70.680..86.874 rows=7 loops=1)
        Group Key: ((events_part.created_at)::date)
        Buffers: shared hit=3 read=6268 written=5116, temp read=473 written=475
        ->  Sort  (cost=30931.21..31351.32 rows=168045 width=13) (actual time=67.899..75.942 rows=167710 loops=1)
              Sort Key: ((events_part.created_at)::date), events_part.customer_id
              Sort Method: external merge  Disk: 3784kB
              Buffers: shared hit=3 read=6268 written=5116, temp read=473 written=475
              ->  Bitmap Heap Scan on events_dec events_part  (cost=5094.89..13472.67 rows=168045 width=13) (actual time=7.857..36.190 rows=167710 loops=1)
                    Recheck Cond: ((created_at >= '2024-12-25'::date) AND (created_at < '2025-01-01'::date))
                    Heap Blocks: exact=5433
                    Buffers: shared hit=3 read=6268 written=5116
                    ->  Bitmap Index Scan on events_dec_pkey  (cost=0.00..5052.88 rows=168045 width=0) (actual time=7.482..7.482 rows=167710 loops=1)
                          Index Cond: ((created_at >= '2024-12-25'::date) AND (created_at < '2025-01-01'::date))
                          Buffers: shared hit=2 read=836 written=708
Planning:
  Buffers: shared hit=55 read=20 dirtied=1 written=20
Planning Time: 0.498 ms
Execution Time: 87.033 ms
```

### 5г. История клиента

**Исходная таблица events**

```text
Sort  (cost=75.55..75.59 rows=18 width=25) (actual time=0.063..0.065 rows=50 loops=1)
  Sort Key: created_at DESC
  Sort Method: quicksort  Memory: 27kB
  Buffers: shared hit=6 read=8
  ->  Bitmap Heap Scan on events  (cost=4.66..75.17 rows=18 width=25) (actual time=0.035..0.055 rows=50 loops=1)
        Recheck Cond: ((customer_id = 777) AND (created_at >= '2024-11-15'::date) AND (created_at < '2024-12-15'::date))
        Heap Blocks: exact=11
        Buffers: shared hit=6 read=8
        ->  Bitmap Index Scan on events_customer_time_idx  (cost=0.00..4.65 rows=18 width=0) (actual time=0.029..0.029 rows=50 loops=1)
              Index Cond: ((customer_id = 777) AND (created_at >= '2024-11-15'::date) AND (created_at < '2024-12-15'::date))
              Buffers: shared read=3
Planning Time: 0.046 ms
Execution Time: 0.072 ms
```

**Партиционированная таблица events_part**

```text
Sort  (cost=91.26..91.31 rows=21 width=25) (actual time=0.041..0.043 rows=50 loops=1)
  Sort Key: events_part.created_at DESC
  Sort Method: quicksort  Memory: 27kB
  Buffers: shared hit=5 read=12
  ->  Append  (cost=4.57..90.80 rows=21 width=25) (actual time=0.011..0.036 rows=50 loops=1)
        Buffers: shared hit=5 read=12
        ->  Bitmap Heap Scan on events_nov events_part_1  (cost=4.57..47.25 rows=11 width=25) (actual time=0.011..0.021 rows=25 loops=1)
              Recheck Cond: ((customer_id = 777) AND (created_at >= '2024-11-15'::date) AND (created_at < '2024-12-15'::date))
              Heap Blocks: exact=5
              Buffers: shared read=9
              ->  Bitmap Index Scan on events_nov_customer_id_created_at_idx  (cost=0.00..4.56 rows=11 width=0) (actual time=0.008..0.008 rows=25 loops=1)
                    Index Cond: ((customer_id = 777) AND (created_at >= '2024-11-15'::date) AND (created_at < '2024-12-15'::date))
                    Buffers: shared read=4
        ->  Bitmap Heap Scan on events_dec events_part_2  (cost=4.55..43.44 rows=10 width=25) (actual time=0.008..0.013 rows=25 loops=1)
              Recheck Cond: ((customer_id = 777) AND (created_at >= '2024-11-15'::date) AND (created_at < '2024-12-15'::date))
              Heap Blocks: exact=5
              Buffers: shared hit=5 read=3
              ->  Bitmap Index Scan on events_dec_customer_id_created_at_idx  (cost=0.00..4.55 rows=10 width=0) (actual time=0.006..0.006 rows=25 loops=1)
                    Index Cond: ((customer_id = 777) AND (created_at >= '2024-11-15'::date) AND (created_at < '2024-12-15'::date))
                    Buffers: shared read=3
Planning:
  Buffers: shared hit=31 read=8
Planning Time: 0.151 ms
Execution Time: 0.050 ms
```
