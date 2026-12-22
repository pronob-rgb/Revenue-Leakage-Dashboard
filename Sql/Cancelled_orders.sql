/*Calculates how many cancelled orders per seller and what is the total value of it?
   (Total value = price*freight_value)
*/
SELECT seller_id,
   COUNT(order_items.order_id) AS cancelled_orders,
   ROUND(SUM(price*freight_value),2) AS total_value
FROM orders
INNER JOIN order_items ON order_items.order_id = orders.order_id
WHERE order_status = 'canceled'
GROUP BY seller_id,
    order_status
ORDER BY cancelled_orders DESC