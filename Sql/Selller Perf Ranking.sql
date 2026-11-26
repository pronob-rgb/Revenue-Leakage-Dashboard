WITH filtered_data AS (
    SELECT order_id,
        order_status,
        order_delivered_customer_date ::DATE,
        order_estimated_delivery_date ::DATE,
        order_delivered_carrier_date::DATE AS order_delivered_carrier
    FROM orders
    WHERE order_status IN('Delivered', 'delivered') AND
    (
        (order_delivered_customer_date IS NOT NULL) AND
        (order_estimated_delivery_date IS NOT NULL) 
    )

    ORDER BY order_delivered_customer_date ASC
),

order_reviews_clean AS (
    SELECT order_id,
        ROUND(AVG(review_score),2) AS avg_review
    FROM order_reviews
    GROUP BY order_id
),

aggregate_stats AS (

    SELECT 
        seller_id,
        avg_review,
        SUM(price+freight_value) AS total_revenue,
        COUNT(DISTINCT filtered_data.order_id) AS total_orders,

        COUNT(DISTINCT
            CASE
                WHEN shipping_limit_date::DATE >= order_delivered_carrier
                THEN filtered_data.order_id
            END) AS On_time_fulfilled_orders,

        COUNT(DISTINCT
            CASE
                WHEN order_delivered_carrier > shipping_limit_date::DATE
                THEN filtered_data.order_id
            END
        ) AS total_late_deliveries,

        ROUND(100.0*COUNT(
            CASE
                WHEN order_delivered_carrier > shipping_limit_date::DATE
                THEN filtered_data.order_id
            END
            )/COUNT(DISTINCT filtered_data.order_id),2
        ) AS late_delivery_pct
         
    FROM filtered_data
    INNER JOIN order_items ON order_items.order_id = filtered_data.order_id
    LEFT JOIN order_reviews_clean ON filtered_data.order_id = order_reviews_clean.order_id
    GROUP BY seller_id,
        avg_review
),

seller_ranking AS (

    SELECT 
        seller_id,
        total_revenue,
        total_orders,
        On_time_fulfilled_orders,
        total_late_deliveries,
        late_delivery_pct,

        DENSE_RANK() OVER(
            ORDER BY total_late_deliveries DESC
        ) AS sellers_revenue_ranking,
        avg_review

    FROM aggregate_stats
)
 SELECT *
FROM seller_ranking
ORDER BY sellers_revenue_ranking ASC

