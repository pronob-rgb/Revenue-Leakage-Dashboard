SELECT seller_id,
   COUNT(DISTINCT CASE
        WHEN order_status = 'canceled' THEN
        orders.order_id
        END) AS cancelled_orders,

     CASE
        WHEN order_status = 'canceled' THEN
        SUM(price) ELSE 0
        END AS cancelled_orders_value
FROM orders
INNER JOIN order_items ON order_items.order_id = orders.order_id
WHERE order_status IN('canceled','delivered')
GROUP BY seller_id,
    order_status
ORDER BY cancelled_orders DESC