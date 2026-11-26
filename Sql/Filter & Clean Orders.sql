/*Filter the dataset to include only orders with an order_status of 'delivered'.
Exclude records where order_delivered_customer_date or order_estimated_delivery_date is NULL.*/

SELECT order_id,
    order_status,
    order_delivered_customer_date ::DATE,
    order_estimated_delivery_date ::DATE
FROM orders
WHERE order_status IN('Delivered', 'delivered') AND
(
    (order_delivered_customer_date IS NOT NULL) AND
    (order_estimated_delivery_date IS NOT NULL)
)

ORDER BY order_delivered_customer_date ASC

