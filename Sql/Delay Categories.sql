WITH filtered_data AS (
    SELECT order_id,
    order_status,
    order_delivered_customer_date::DATE,
    order_estimated_delivery_date::DATE,
    order_delivered_carrier_date,
    order_purchase_timestamp::DATE AS order_purchase_date
    FROM orders
    WHERE order_status = 'delivered' AND
    (
        (order_delivered_customer_date IS NOT NULL) AND
        (order_estimated_delivery_date IS NOT NULL) AND
        (order_delivered_customer_date > order_estimated_delivery_date)
    )

), 

delayed_categories AS (
    SELECT filtered_data.order_id,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        order_delivered_carrier_date,
        MAX(shipping_limit_date) AS max_shipping_limit_date,
        order_purchase_date,

        CASE
            WHEN 
            order_delivered_carrier_date::DATE > MAX(shipping_limit_date::DATE) 
                THEN 'Shipping delay' ELSE 'Carrier delay' 
        END AS delay_stage,

         CASE
            WHEN order_delivered_carrier_date::DATE > MAX(shipping_limit_date::DATE) THEN 
                order_delivered_carrier_date::DATE - MAX(shipping_limit_date::DATE) 
                ELSE
                order_delivered_customer_date::DATE - order_estimated_delivery_date::DATE
        END AS delay_days
    FROM filtered_data

    INNER JOIN order_items ON filtered_data.order_id = order_items.order_id
    GROUP BY filtered_data.order_id,
        order_delivered_customer_date,
        order_estimated_delivery_date,
        order_delivered_carrier_date,
        order_purchase_date
)

SELECT 
    TO_CHAR(order_purchase_date,'yyyy-mm') AS year_month,
    COUNT(order_id) AS total_delayed_orders,
    SUM(
        CASE WHEN delay_stage = 'Shipping delay' THEN 1 ELSE 0 END
    ) AS shipping_delay,

    SUM(
        CASE WHEN delay_stage = 'Carrier delay' THEN 1 ELSE 0 END
    ) AS carrier_delay,
    ROUND(AVG(delay_days), 2) AS avg_delay_days,
    ROUND(
        100.0 * COUNT(order_id) / SUM(COUNT(order_id)) OVER (), 2
    ) AS delay_pct
FROM delayed_categories
GROUP BY year_month
HAVING COUNT(order_id) > 10
ORDER BY year_month