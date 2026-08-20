-- Query 1: Check row count of each table

SELECT
  'customers' AS table_name,
  COUNT(*) AS row_count
FROM `olist-data-analysis-2026.olist_raw.customers`

UNION ALL

SELECT
  'orders',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.orders`

UNION ALL

SELECT
  'order_items',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.order_items`

UNION ALL

SELECT
  'order_payments',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.order_payments`

UNION ALL

SELECT
  'order_reviews',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.order_reviews`

UNION ALL

SELECT
  'products',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.products`

UNION ALL

SELECT
  'sellers',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.sellers`

UNION ALL

SELECT
  'product_category_name_translation',
  COUNT(*)
FROM `olist-data-analysis-2026.olist_raw.product_category_name_translation`;


-- Query 2: Preview the orders table

SELECT *
FROM `olist-data-analysis-2026.olist_raw.orders`
LIMIT 10;


-- Query 3: Check order status distribution

SELECT
  order_status,
  COUNT(*) AS order_count
FROM `olist-data-analysis-2026.olist_raw.orders`
GROUP BY order_status
ORDER BY order_count DESC;


-- Query 4: Check the date range and days with orders

SELECT
  MIN(order_purchase_timestamp) AS first_order,
  MAX(order_purchase_timestamp) AS last_order,
  COUNT(DISTINCT DATE(order_purchase_timestamp)) AS days_with_orders
FROM `olist-data-analysis-2026.olist_raw.orders`;


-- Query 5: Preview the product category name translation table

SELECT *
FROM `olist-data-analysis-2026.olist_raw.product_category_name_translation`
LIMIT 5;



