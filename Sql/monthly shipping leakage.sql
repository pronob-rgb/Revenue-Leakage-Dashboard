/* Monthly value tied to late deliveries, Jan 2017 to Aug 2018 (complete months only).
   Order counts and rates are per ORDER; value and freight are summed from items.*/

WITH order_value AS (
    SELECT order_id, COUNT(*) AS items, SUM(price) AS price, SUM(freight_value) AS freight
    FROM order_items
    GROUP BY order_id
),
base AS (
    SELECT
        TO_CHAR(order_purchase_timestamp,'yyyy-mm') AS year_month,
        order_delivered_customer_date::DATE > order_estimated_delivery_date::DATE AS is_late,
        items,price,freight
    FROM orders o
    JOIN order_value v ON v.order_id = o.order_id
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
      AND order_purchase_timestamp BETWEEN DATE '2017-01-01' AND DATE '2018-09-01'
)
SELECT
    year_month,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE is_late) AS total_late_orders,
    ROUND(100.0 * COUNT(*) FILTER (WHERE is_late) / COUNT(*), 2) AS late_orders_pct,
    COALESCE(SUM(freight) FILTER (WHERE is_late), 0) AS late_orders_total_freight,
    COALESCE(SUM(price)   FILTER (WHERE is_late), 0) AS total_late_orders_value,
    SUM(items) AS total_items,
    COALESCE(SUM(items) FILTER (WHERE is_late), 0) AS late_items
FROM base
GROUP BY year_month
ORDER BY year_month;