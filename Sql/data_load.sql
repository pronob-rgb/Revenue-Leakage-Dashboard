COPY orders
FROM 'D:\New folder\Revenue Leakage Dashboard\Raw Data\olist_orders_dataset.csv'
DELIMITER ',' CSV HEADER;

COPY order_items
FROM 'D:\New folder\Revenue Leakage Dashboard\Raw Data\olist_order_items_dataset.csv'
DELIMITER ',' CSV HEADER;

COPY order_payments
FROM 'D:\New folder\Revenue Leakage Dashboard\Raw Data\olist_order_payments_dataset.csv'
DELIMITER ',' CSV HEADER;

COPY order_reviews
FROM 'D:\New folder\Revenue Leakage Dashboard\Raw Data\olist_order_reviews_dataset.csv'
DELIMITER ',' CSV HEADER;

COPY products
FROM 'D:\New folder\Revenue Leakage Dashboard\Raw Data\olist_products_dataset.csv'
DELIMITER ',' CSV HEADER;

COPY product_category_name_translation
FROM 'D:\New folder\Revenue Leakage Dashboard\Raw Data\product_category_name_translation.csv'
DELIMITER ',' CSV HEADER;

