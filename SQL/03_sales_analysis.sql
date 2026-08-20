-- Query 1: Analyze monthly orders and revenue

SELECT
  DATE_TRUNC(DATE(o.order_purchase_timestamp), MONTH) AS order_month,
  COUNT(DISTINCT o.order_id) AS orders,
  ROUND(SUM(oi.price), 2) AS product_revenue,
  ROUND(SUM(oi.freight_value), 2) AS freight_value,
  ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
FROM `olist-data-analysis-2026.olist_raw.orders` o
JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  USING (order_id)
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;


