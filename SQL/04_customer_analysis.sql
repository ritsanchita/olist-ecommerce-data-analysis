-- Query 1: Analyze customer purchasing overview

SELECT
  COUNT(DISTINCT order_id) AS delivered_orders,

  COUNT(DISTINCT customer_unique_id) AS unique_customers,

  ROUND(
    SAFE_DIVIDE(
      COUNT(DISTINCT order_id),
      COUNT(DISTINCT customer_unique_id)
    ),
    2
  ) AS avg_orders_per_customer

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered';


-- Query 2: Analyze repeat purchase behavior

WITH customer_orders AS (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
  FROM `olist-data-analysis-2026.olist_raw.orders` o
  JOIN `olist-data-analysis-2026.olist_raw.customers` c
    ON o.customer_id = c.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)

SELECT
  CASE
    WHEN total_orders = 1 THEN 'One-time customer'
    ELSE 'Repeat customer'
  END AS customer_type,

  COUNT(*) AS customers,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ),
    2
  ) AS customer_share_pct

FROM customer_orders

GROUP BY customer_type

ORDER BY customers DESC;


-- Query 3: Analyze customer and order distribution by state

SELECT
  c.customer_state,

  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

  COUNT(DISTINCT o.order_id) AS delivered_orders,

  ROUND(
    SAFE_DIVIDE(
      COUNT(DISTINCT o.order_id),
      COUNT(DISTINCT c.customer_unique_id)
    ),
    2
  ) AS avg_orders_per_customer

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY delivered_orders DESC;


-- Query 4: Analyze top customer cities by delivered orders

SELECT
  c.customer_city,

  c.customer_state,

  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

  COUNT(DISTINCT o.order_id) AS delivered_orders

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY
  c.customer_city,
  c.customer_state

ORDER BY delivered_orders DESC

LIMIT 15;


-- Query 5: Analyze customer spending by state

SELECT
  c.customer_state,

  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

  COUNT(DISTINCT o.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT c.customer_unique_id)
    ),
    2
  ) AS avg_revenue_per_customer

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY product_revenue DESC;


-- Query 6: Analyze top customer cities by product revenue

SELECT
  c.customer_city,
  c.customer_state,

  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

  COUNT(DISTINCT o.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT c.customer_unique_id)
    ),
    2
  ) AS avg_revenue_per_customer

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY
  c.customer_city,
  c.customer_state

ORDER BY product_revenue DESC

LIMIT 15;


-- Query 7: Compare revenue contribution of one-time vs repeat customers

WITH customer_orders AS (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count
  FROM `olist-data-analysis-2026.olist_raw.customers` c
  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),

customer_revenue AS (
  SELECT
    c.customer_unique_id,
    SUM(oi.price) AS product_revenue
  FROM `olist-data-analysis-2026.olist_raw.customers` c
  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON c.customer_id = o.customer_id
  JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
    ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)

SELECT
  CASE
    WHEN co.order_count = 1 THEN 'One-time customer'
    ELSE 'Repeat customer'
  END AS customer_type,

  COUNT(*) AS customers,

  ROUND(SUM(cr.product_revenue), 2) AS total_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(cr.product_revenue),
      SUM(SUM(cr.product_revenue)) OVER ()
    ),
    2
  ) AS revenue_share_pct,

  ROUND(
    SAFE_DIVIDE(
      SUM(cr.product_revenue),
      COUNT(*)
    ),
    2
  ) AS avg_revenue_per_customer

FROM customer_orders co

JOIN customer_revenue cr
  ON co.customer_unique_id = cr.customer_unique_id

GROUP BY customer_type

ORDER BY
  CASE customer_type
    WHEN 'One-time customer' THEN 1
    WHEN 'Repeat customer' THEN 2
  END;


-- Query 8: Analyze purchase frequency among customers

WITH customer_orders AS (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count
  FROM `olist-data-analysis-2026.olist_raw.customers` c
  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)

SELECT
  CASE
    WHEN order_count = 1 THEN '1 order'
    WHEN order_count = 2 THEN '2 orders'
    WHEN order_count BETWEEN 3 AND 5 THEN '3 - 5 orders'
    ELSE '6+ orders'
  END AS purchase_frequency,

  COUNT(*) AS customers,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ),
    2
  ) AS customer_share_pct

FROM customer_orders

GROUP BY purchase_frequency

ORDER BY
  CASE purchase_frequency
    WHEN '1 order' THEN 1
    WHEN '2 orders' THEN 2
    WHEN '3 - 5 orders' THEN 3
    WHEN '6+ orders' THEN 4
  END;


-- Query 9: Compare average order value by customer type

WITH customer_orders AS (
  SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS order_count
  FROM `olist-data-analysis-2026.olist_raw.customers` c
  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
),

order_revenue AS (
  SELECT
    c.customer_unique_id,
    o.order_id,
    SUM(oi.price) AS order_value
  FROM `olist-data-analysis-2026.olist_raw.customers` c
  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON c.customer_id = o.customer_id
  JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
    ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY
    c.customer_unique_id,
    o.order_id
)

SELECT
  CASE
    WHEN co.order_count = 1 THEN 'One-time customer'
    ELSE 'Repeat customer'
  END AS customer_type,

  COUNT(DISTINCT orv.order_id) AS delivered_orders,

  ROUND(
    SUM(orv.order_value),
    2
  ) AS total_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(orv.order_value),
      COUNT(DISTINCT orv.order_id)
    ),
    2
  ) AS avg_order_value

FROM customer_orders co

JOIN order_revenue orv
  ON co.customer_unique_id = orv.customer_unique_id

GROUP BY customer_type

ORDER BY
  CASE customer_type
    WHEN 'One-time customer' THEN 1
    WHEN 'Repeat customer' THEN 2
  END;

