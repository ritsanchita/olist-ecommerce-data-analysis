-- Query 1: Executive Overview KPIs

SELECT
  COUNT(DISTINCT o.order_id) AS delivered_orders,
  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
  COUNT(DISTINCT oi.seller_id) AS active_sellers,
  ROUND(SUM(oi.price), 2) AS product_revenue,
  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT o.order_id)
    ),
    2
  ) AS avg_order_value

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered';



-- Query 2: Monthly revenue trend

SELECT
  DATE_TRUNC(DATE(o.order_purchase_timestamp), MONTH) AS order_month,

  COUNT(DISTINCT o.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT o.order_id)
    ),
    2
  ) AS avg_order_value

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY order_month

ORDER BY order_month;



-- Query 3: Product category revenue

SELECT
  COALESCE(
    pct.string_field_1,
    p.product_category_name,
    'Unknown'
  ) AS product_category,

  COUNT(DISTINCT oi.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(oi.price),
      SUM(SUM(oi.price)) OVER ()
    ),
    2
  ) AS revenue_share_pct

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

JOIN `olist-data-analysis-2026.olist_raw.products` p
  ON oi.product_id = p.product_id

LEFT JOIN `olist-data-analysis-2026.olist_raw.product_category_name_translation` pct
  ON p.product_category_name = pct.string_field_0

WHERE o.order_status = 'delivered'

GROUP BY product_category

ORDER BY product_revenue DESC;



-- Query 4: Analyze sales performance by customer state

SELECT
  c.customer_state,

  COUNT(DISTINCT o.order_id) AS delivered_orders,

  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT o.order_id)
    ),
    2
  ) AS avg_order_value

FROM `olist-data-analysis-2026.olist_raw.orders` o

JOIN `olist-data-analysis-2026.olist_raw.customers` c
  ON o.customer_id = c.customer_id

JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY product_revenue DESC;



-- Query 5: Analyze customer type distribution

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
    WHEN order_count = 1 THEN 'One-time customer'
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

ORDER BY
  CASE customer_type
    WHEN 'One-time customer' THEN 1
    WHEN 'Repeat customer' THEN 2
  END;



-- Query 6: Compare revenue and average order value by customer type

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

  ROUND(SUM(orv.order_value), 2) AS total_revenue,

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



-- Query 7: Analyze top customer cities by delivered orders and revenue

SELECT
  c.customer_city,
  c.customer_state,

  COUNT(DISTINCT o.order_id) AS delivered_orders,

  COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT o.order_id)
    ),
    2
  ) AS avg_order_value

FROM `olist-data-analysis-2026.olist_raw.customers` c

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON c.customer_id = o.customer_id

JOIN `olist-data-analysis-2026.olist_raw.order_items` oi
  ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY
  c.customer_city,
  c.customer_state

ORDER BY product_revenue DESC

LIMIT 20;



-- Query 8: Compare product category order volume and revenue efficiency

WITH category_performance AS (
  SELECT
    COALESCE(
      pct.string_field_1,
      p.product_category_name,
      'Unknown'
    ) AS product_category,

    COUNT(DISTINCT oi.order_id) AS delivered_orders,

    SUM(oi.price) AS product_revenue

  FROM `olist-data-analysis-2026.olist_raw.order_items` oi

  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON oi.order_id = o.order_id

  JOIN `olist-data-analysis-2026.olist_raw.products` p
    ON oi.product_id = p.product_id

  LEFT JOIN `olist-data-analysis-2026.olist_raw.product_category_name_translation` pct
    ON p.product_category_name = pct.string_field_0

  WHERE o.order_status = 'delivered'

  GROUP BY product_category
)

SELECT
  product_category,
  delivered_orders,

  ROUND(product_revenue, 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(product_revenue, delivered_orders),
    2
  ) AS avg_revenue_per_order

FROM category_performance

ORDER BY avg_revenue_per_order DESC;



-- Query 9: Seller Segment Analysis

WITH seller_performance AS (
  SELECT
    oi.seller_id,

    COUNT(DISTINCT oi.order_id) AS delivered_orders,

    ROUND(SUM(oi.price), 2) AS product_revenue

  FROM `olist-data-analysis-2026.olist_raw.order_items` oi

  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON oi.order_id = o.order_id

  WHERE o.order_status = 'delivered'

  GROUP BY oi.seller_id
)

SELECT
  CASE
    WHEN product_revenue >= 100000 THEN 'High Revenue Seller'
    WHEN product_revenue >= 50000 THEN 'Medium Revenue Seller'
    ELSE 'Low Revenue Seller'
  END AS seller_segment,

  COUNT(*) AS sellers,

  SUM(delivered_orders) AS delivered_orders,

  ROUND(SUM(product_revenue), 2) AS product_revenue

FROM seller_performance

GROUP BY seller_segment

ORDER BY
  CASE seller_segment
    WHEN 'High Revenue Seller' THEN 1
    WHEN 'Medium Revenue Seller' THEN 2
    WHEN 'Low Revenue Seller' THEN 3
  END;



-- Query 10: Top sellers by product revenue

WITH seller_revenue AS (
  SELECT
    oi.seller_id,

    COUNT(DISTINCT oi.order_id) AS delivered_orders,

    ROUND(SUM(oi.price), 2) AS product_revenue

  FROM `olist-data-analysis-2026.olist_raw.order_items` oi

  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON oi.order_id = o.order_id

  WHERE o.order_status = 'delivered'

  GROUP BY oi.seller_id
)

SELECT
  seller_id,
  delivered_orders,
  product_revenue,

  ROUND(
    SAFE_DIVIDE(
      product_revenue,
      delivered_orders
    ),
    2
  ) AS avg_revenue_per_order

FROM seller_revenue

ORDER BY product_revenue DESC

LIMIT 20;



-- Query 11: Seller Revenue Concentration

WITH seller_revenue AS (
  SELECT
    oi.seller_id,

    SUM(oi.price) AS product_revenue

  FROM `olist-data-analysis-2026.olist_raw.order_items` oi

  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON oi.order_id = o.order_id

  WHERE o.order_status = 'delivered'

  GROUP BY oi.seller_id
),

seller_ranked AS (
  SELECT
    seller_id,
    product_revenue,

    ROW_NUMBER() OVER (
      ORDER BY product_revenue DESC
    ) AS seller_rank,

    SUM(product_revenue) OVER () AS total_revenue

  FROM seller_revenue
)

SELECT
  seller_rank,
  seller_id,

  ROUND(product_revenue, 2) AS product_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      product_revenue,
      total_revenue
    ),
    2
  ) AS revenue_share_pct,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(product_revenue) OVER (
        ORDER BY seller_rank
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
      ),
      total_revenue
    ),
    2
  ) AS cumulative_revenue_share_pct

FROM seller_ranked

WHERE seller_rank <= 20

ORDER BY seller_rank;


