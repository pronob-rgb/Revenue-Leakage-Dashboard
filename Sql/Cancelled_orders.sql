/* Cancelled orders and their value per seller.
   Value = price + freight. order_items has one row per unit, so no quantity multiplier.
   Cancelled orders that have no item rows cannot be tied to a seller and are not included. */

SELECT seller_id,
   COUNT(DISTINCT orders.order_id) AS cancelled_orders,
   COUNT(*) AS cancelled_items,
   ROUND(SUM(price + freight_value),2) AS total_value
FROM orders
JOIN order_items ON order_items.order_id = orders.order_id
WHERE order_status = 'canceled'
GROUP BY seller_id
ORDER BY cancelled_orders DESC,total_value DESC