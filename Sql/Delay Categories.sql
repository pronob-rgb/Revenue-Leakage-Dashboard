/* Where does the delay start? One row per delivered order, grouped by purchase month.
   Shipping delay = handed to carrier after the latest shipping limit date on the order.
   Carrier delay  = handed over on time but still arrived late.
   Unknown = carrier hand-over date is missing. */

WITH limits AS (
    SELECT order_id, MAX(shipping_limit_date)::DATE AS ship_limit
    FROM order_items
    GROUP BY order_id
),
base AS (
    SELECT
        o.order_id,
        TO_CHAR(order_purchase_timestamp,'yyyy-mm') AS year_month,
        order_delivered_customer_date::DATE - o.order_estimated_delivery_date::DATE AS days_late,
        order_delivered_carrier_date::DATE - l.ship_limit AS handover_days_late
    FROM orders o
    JOIN limits l ON l.order_id = o.order_id
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
      AND order_purchase_timestamp BETWEEN DATE '2017-01-01' AND DATE '2018-09-01'
)
SELECT
    year_month,
    COUNT(*) FILTER (WHERE days_late > 0) AS total_delayed_orders,
    COUNT(*) FILTER (WHERE days_late > 0 AND handover_days_late > 0)  AS shipping_delay,
    COUNT(*) FILTER (WHERE days_late > 0 AND handover_days_late <= 0) AS carrier_delay,
    ROUND(AVG(days_late) FILTER (WHERE days_late > 0), 2) AS avg_delay_days,

    ROUND(AVG(handover_days_late) FILTER(
        WHERE days_late > 0 AND handover_days_late > 0), 2) AS avg_seller_handover_delay_days,

    ROUND(100.0 * COUNT(*) FILTER (WHERE days_late > 0) / COUNT(*), 2) AS late_rate_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE days_late > 0)
          / SUM(COUNT(*) FILTER (WHERE days_late > 0)) OVER (), 2) AS delay_pct  -- month's share of all late orders
FROM base
GROUP BY year_month
ORDER BY year_month;