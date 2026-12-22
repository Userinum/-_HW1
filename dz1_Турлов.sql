SET search_path TO dz1;

-- Задача 1
WITH purchases AS (
    SELECT DISTINCT customer_id, date_trunc('month', created_at)::date AS purchase_month
    FROM orders
    WHERE status <> 'cancelled'
),
cohorts AS (
    SELECT customer_id, min(purchase_month) AS cohort_month
    FROM purchases
    GROUP BY customer_id
),
sizes AS (
    SELECT cohort_month, count(*) AS cohort_size
    FROM cohorts
    GROUP BY cohort_month
),
activity AS (
    SELECT c.cohort_month, p.purchase_month, count(*) AS buyers
    FROM cohorts c
    JOIN purchases p ON p.customer_id = c.customer_id
    GROUP BY c.cohort_month, p.purchase_month
),
retention AS (
    SELECT s.cohort_month, s.cohort_size, m.n,
           round(100.0 * coalesce(a.buyers, 0) / s.cohort_size, 1) AS pct
    FROM sizes s
    CROSS JOIN generate_series(0, 6) AS m(n)
    LEFT JOIN activity a ON a.cohort_month = s.cohort_month
                        AND a.purchase_month = s.cohort_month + m.n * interval '1 month'
    WHERE s.cohort_month + m.n * interval '1 month' < date '2025-01-01'
)
SELECT cohort_month, cohort_size,
       max(pct) FILTER (WHERE n = 0) AS m0,
       max(pct) FILTER (WHERE n = 1) AS m1,
       max(pct) FILTER (WHERE n = 2) AS m2,
       max(pct) FILTER (WHERE n = 3) AS m3,
       max(pct) FILTER (WHERE n = 4) AS m4,
       max(pct) FILTER (WHERE n = 5) AS m5,
       max(pct) FILTER (WHERE n = 6) AS m6
FROM retention
GROUP BY cohort_month, cohort_size
ORDER BY cohort_month;

-- Задача 2а
WITH steps AS (
    SELECT CASE event_type
               WHEN 'view' THEN 1
               WHEN 'cart' THEN 2
               WHEN 'order' THEN 3
           END AS step,
           event_type, count(DISTINCT customer_id) AS customers
    FROM events
    GROUP BY event_type
)
SELECT step, event_type, customers,
       round(100.0 * customers / lag(customers) OVER (ORDER BY step), 2) AS prev_pct,
       round(100.0 * customers / first_value(customers) OVER (ORDER BY step), 2) AS first_pct
FROM steps
ORDER BY step;

-- Задача 2б
WITH weekly AS (
    SELECT date_trunc('week', created_at)::date AS week_start,
           count(DISTINCT created_at::date) AS days,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'view') AS viewers,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'cart') AS carts,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'order') AS buyers
    FROM events
    GROUP BY week_start
)
SELECT week_start, days, viewers, carts, buyers,
       round(100.0 * carts / nullif(viewers, 0), 2) AS view_cart_pct,
       round(100.0 * buyers / nullif(carts, 0), 2) AS cart_order_pct,
       round(100.0 * buyers / nullif(viewers, 0), 2) AS view_order_pct
FROM weekly
ORDER BY week_start;

-- Задача 3а
WITH calendar AS (
    SELECT generate_series(timestamp '2024-01-01', timestamp '2024-12-31',
                           interval '1 day')::date AS day
),
sales AS (
    SELECT o.created_at::date AS day, sum(i.quantity * i.unit_price) AS revenue
    FROM orders o
    JOIN order_items i ON i.order_id = o.order_id
    WHERE o.status <> 'cancelled'
      AND o.created_at >= date '2024-01-01'
      AND o.created_at < date '2025-01-01'
    GROUP BY o.created_at::date
),
daily AS (
    SELECT c.day, coalesce(s.revenue, 0.00) AS revenue
    FROM calendar c
    LEFT JOIN sales s ON s.day = c.day
)
SELECT day, revenue,
       round(avg(revenue) OVER (
           ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ), 2) AS avg_7_days,
       sum(revenue) OVER (
           PARTITION BY date_trunc('month', day)
           ORDER BY day ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS month_total
FROM daily
ORDER BY day;

-- Задача 3б
WITH monthly AS (
    SELECT date_trunc('month', o.created_at)::date AS month,
           p.category, sum(i.quantity * i.unit_price) AS revenue
    FROM orders o
    JOIN order_items i ON i.order_id = o.order_id
    JOIN products p ON p.product_id = i.product_id
    WHERE o.status <> 'cancelled'
    GROUP BY month, p.category
),
ranked AS (
    SELECT month, category, revenue,
           row_number() OVER (PARTITION BY month ORDER BY revenue DESC, category) AS place,
           sum(revenue) OVER (PARTITION BY month) AS month_total,
           lag(revenue) OVER (PARTITION BY category ORDER BY month) AS prev_revenue
    FROM monthly
)
SELECT month, place, category, revenue,
       round(100.0 * revenue / month_total, 2) AS share_pct,
       round(100.0 * (revenue - prev_revenue) / nullif(prev_revenue, 0), 2) AS change_pct
FROM ranked
WHERE place <= 3
ORDER BY month, place;

-- Задача 4.1 до
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_type, count(*)
FROM events
WHERE created_at::date = date '2024-12-10'
GROUP BY event_type;

-- Задача 4.2 до
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, event_type, product_id, created_at
FROM events
WHERE customer_id = 777
ORDER BY created_at DESC
LIMIT 20;

-- Задача 4.3 до
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM customers
WHERE lower(email) = 'user4242@example.com';

-- Задача 4.1 после
CREATE INDEX events_time_idx ON events (created_at) INCLUDE (event_type);

EXPLAIN (ANALYZE, BUFFERS)
SELECT event_type, count(*)
FROM events
WHERE created_at >= timestamp '2024-12-10 00:00:00'
  AND created_at <  timestamp '2024-12-11 00:00:00'
GROUP BY event_type;

-- Задача 4.2 после
CREATE INDEX events_customer_time_idx ON events (customer_id, created_at);

EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, event_type, product_id, created_at
FROM events
WHERE customer_id = 777
ORDER BY created_at DESC
LIMIT 20;

-- Задача 4.3 после
CREATE INDEX customers_lower_email_idx ON customers (lower(email));
ANALYZE customers;

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM customers
WHERE lower(email) = 'user4242@example.com';

-- Задача 5а
SELECT 50000000::bigint * 395 AS rows_13_months,
       round(50000000::bigint * 395 * 120 / 1e12, 2) AS size_tb;

-- Задача 5г
CREATE TABLE events_part (
    LIKE events INCLUDING CONSTRAINTS,
    PRIMARY KEY (created_at, event_id),
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
) PARTITION BY RANGE (created_at);

CREATE TABLE events_oct PARTITION OF events_part
    FOR VALUES FROM ('2024-10-01') TO ('2024-11-01');
CREATE TABLE events_nov PARTITION OF events_part
    FOR VALUES FROM ('2024-11-01') TO ('2024-12-01');
CREATE TABLE events_dec PARTITION OF events_part
    FOR VALUES FROM ('2024-12-01') TO ('2025-01-01');

INSERT INTO events_part
SELECT * FROM events;

CREATE INDEX events_part_customer_time_idx ON events_part (customer_id, created_at);
ANALYZE events_part;

-- Задача 5г. Воронка до
EXPLAIN (ANALYZE, BUFFERS)
WITH daily AS (
    SELECT created_at::date AS day,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'view') AS viewers,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'cart') AS carts,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'order') AS buyers
    FROM events
    WHERE created_at >= date '2024-12-25'
      AND created_at < date '2025-01-01'
    GROUP BY created_at::date
)
SELECT day, viewers, carts, buyers,
       round(100.0 * carts / nullif(viewers, 0), 2) AS view_cart_pct,
       round(100.0 * buyers / nullif(carts, 0), 2) AS cart_order_pct,
       round(100.0 * buyers / nullif(viewers, 0), 2) AS view_order_pct
FROM daily
ORDER BY day;

-- Задача 5г. Воронка после
EXPLAIN (ANALYZE, BUFFERS)
WITH daily AS (
    SELECT created_at::date AS day,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'view') AS viewers,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'cart') AS carts,
           count(DISTINCT customer_id) FILTER (WHERE event_type = 'order') AS buyers
    FROM events_part
    WHERE created_at >= date '2024-12-25'
      AND created_at < date '2025-01-01'
    GROUP BY created_at::date
)
SELECT day, viewers, carts, buyers,
       round(100.0 * carts / nullif(viewers, 0), 2) AS view_cart_pct,
       round(100.0 * buyers / nullif(carts, 0), 2) AS cart_order_pct,
       round(100.0 * buyers / nullif(viewers, 0), 2) AS view_order_pct
FROM daily
ORDER BY day;

-- Задача 5г. История до
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, event_type, product_id, created_at
FROM events
WHERE customer_id = 777
  AND created_at >= date '2024-11-15'
  AND created_at < date '2024-12-15'
ORDER BY created_at DESC;

-- Задача 5г. История после
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, event_type, product_id, created_at
FROM events_part
WHERE customer_id = 777
  AND created_at >= date '2024-11-15'
  AND created_at < date '2024-12-15'
ORDER BY created_at DESC;

-- Задача 5г. Удаление строк
BEGIN;
DO $$
DECLARE
    started timestamptz := clock_timestamp();
BEGIN
    DELETE FROM events_part
    WHERE created_at >= date '2024-10-01'
      AND created_at < date '2024-11-01';
    RAISE NOTICE 'DELETE %', clock_timestamp() - started;
END $$;
ROLLBACK;

-- Задача 5г. Отключение и удаление партиции
BEGIN;
DO $$
DECLARE
    started timestamptz := clock_timestamp();
BEGIN
    ALTER TABLE events_part DETACH PARTITION events_oct;
    DROP TABLE events_oct;
    RAISE NOTICE 'DETACH + DROP %', clock_timestamp() - started;
END $$;
ROLLBACK;
