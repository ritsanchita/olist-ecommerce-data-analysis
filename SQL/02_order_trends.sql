-- Query 1: Analyze monthly delivered orders and month-over-month growth

WITH monthly_sales AS (
  SELECT
    DATE_TRUNC(DATE(order_purchase_timestamp), MONTH) AS order_month,
    COUNT(*) AS orders
  FROM `olist-data-analysis-2026.olist_raw.orders`
  WHERE order_status = 'delivered'
  GROUP BY order_month
)

SELECT
  order_month,
  orders,
  ROUND(
    100 * SAFE_DIVIDE(
      orders - LAG(orders) OVER (ORDER BY order_month),
      LAG(orders) OVER (ORDER BY order_month)
    ),
    2
  ) AS growth_pct
FROM monthly_sales
ORDER BY order_month;


