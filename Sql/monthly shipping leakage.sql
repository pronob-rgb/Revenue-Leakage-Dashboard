WITH Filtered_data AS (
SELECT order_id,
    order_status,
    order_purchase_timestamp::DATE AS order_purchase_date,
    order_delivered_customer_date::DATE,
    order_estimated_delivery_date::DATE

FROM orders
WHERE order_status IN('Delivered', 'delivered') AND
    (
        (order_delivered_customer_date IS NOT NULL) AND
        (order_estimated_delivery_date IS NOT NULL)
    )
)

SELECT order_purchase_date,
    COUNT(Filtered_data.order_id) AS total_orders,
    COUNT(CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN Filtered_data.order_id
        END) AS total_late_orders,

    ROUND(100.0*
        COUNT(CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN Filtered_data.order_id
        END)/COUNT(Filtered_data.order_id),2
    ) AS late_orders_pct,

    SUM(CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN freight_value
        END) AS late_orders_total_freight,

     SUM(CASE
            WHEN order_delivered_customer_date > order_estimated_delivery_date
                THEN price
        END) AS total_late_orders_value
FROM Filtered_data
INNER JOIN order_items ON order_items.order_id = Filtered_data.order_id
GROUP BY order_purchase_date