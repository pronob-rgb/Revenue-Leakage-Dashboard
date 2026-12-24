/* One row per seller. "Late" here means the SELLER handed over after the shipping limit date.
   Rate ranking only covers sellers with at least 30 measurable orders. */
   
WITH seller_orders AS (
    SELECT
        seller_id,
        o.order_id,
        SUM(price + freight_value) AS revenue,
        MAX(shipping_limit_date)::DATE AS ship_limit,
        order_delivered_carrier_date::DATE AS handover
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE order_status = 'delivered'
      AND order_delivered_customer_date IS NOT NULL
      AND order_estimated_delivery_date IS NOT NULL
    GROUP BY seller_id, o.order_id, order_delivered_carrier_date
),
reviews AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
),
stats AS (
    SELECT
        seller_id,
        SUM(revenue) AS total_revenue,
        COUNT(*) AS total_orders,
        COUNT(*) FILTER (WHERE handover <= ship_limit) AS on_time_fulfilled_orders,
        COUNT(*) FILTER (WHERE handover > ship_limit) AS total_late_deliveries,
        ROUND(100.0 * COUNT(*) FILTER (WHERE handover > ship_limit)
              / NULLIF(COUNT(handover),0), 2) AS late_delivery_pct,
        COUNT(handover) AS measurable_orders,
        ROUND(AVG(review_score), 2) AS avg_review
    FROM seller_orders s
    LEFT JOIN reviews r ON r.order_id = s.order_id
    GROUP BY seller_id
)
SELECT
    seller_id, total_revenue, total_orders, on_time_fulfilled_orders,
    total_late_deliveries, late_delivery_pct,
    DENSE_RANK() OVER (ORDER BY total_late_deliveries DESC) AS sellers_revenue_ranking,
    avg_review,
    CASE WHEN measurable_orders >= 30 THEN
        DENSE_RANK() OVER (PARTITION BY measurable_orders >= 30 ORDER BY late_delivery_pct DESC)
    END AS late_rate_rank
FROM stats
ORDER BY sellers_revenue_ranking, seller_id;

