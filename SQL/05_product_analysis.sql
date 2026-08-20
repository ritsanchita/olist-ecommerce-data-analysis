-- Query 1: Analyze top product categories by revenue from delivered orders

SELECT
  COALESCE(
    pct.string_field_1,
    p.product_category_name,
    'Unknown'
  ) AS product_category,

  COUNT(DISTINCT oi.order_id) AS orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(SUM(oi.freight_value), 2) AS freight_value,

  ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.products` p
  ON oi.product_id = p.product_id

LEFT JOIN `olist-data-analysis-2026.olist_raw.product_category_name_translation` pct
  ON p.product_category_name = pct.string_field_0

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY product_category

ORDER BY total_revenue DESC

LIMIT 15;


-- Query 2: Analyze top-selling individual products by units sold

SELECT
  oi.product_id,

  COUNT(*) AS units_sold,

  COUNT(DISTINCT oi.order_id) AS orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(SUM(oi.price + oi.freight_value), 2) AS total_order_value

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.product_id

ORDER BY units_sold DESC

LIMIT 15;


-- Query 3: Analyze product category contribution to total product revenue

WITH category_sales AS (
  SELECT
    COALESCE(
      pct.string_field_1,
      p.product_category_name,
      'Unknown'
    ) AS product_category,

    SUM(oi.price) AS product_revenue

  FROM `olist-data-analysis-2026.olist_raw.order_items` oi

  JOIN `olist-data-analysis-2026.olist_raw.products` p
    ON oi.product_id = p.product_id

  LEFT JOIN `olist-data-analysis-2026.olist_raw.product_category_name_translation` pct
    ON p.product_category_name = pct.string_field_0

  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON oi.order_id = o.order_id

  WHERE o.order_status = 'delivered'

  GROUP BY product_category
)

SELECT
  product_category,

  ROUND(product_revenue, 2) AS product_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      product_revenue,
      SUM(product_revenue) OVER ()
    ),
    2
  ) AS revenue_share_pct

FROM category_sales

ORDER BY product_revenue DESC

LIMIT 15;


-- Query 4: Analyze revenue concentration across product categories

WITH category_revenue AS (
  SELECT
    COALESCE(
      pct.string_field_1,
      p.product_category_name,
      'Unknown'
    ) AS product_category,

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
),

ranked_categories AS (
  SELECT
    product_category,
    product_revenue,

    RANK() OVER (
      ORDER BY product_revenue DESC
    ) AS revenue_rank

  FROM category_revenue
)

SELECT
  CASE
    WHEN revenue_rank <= 5 THEN 'Top 5'
    WHEN revenue_rank <= 10 THEN 'Top 6 - 10'
    ELSE 'All Other Categories'
  END AS category_group,

  COUNT(*) AS categories,

  ROUND(
    SUM(product_revenue),
    2
  ) AS total_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(product_revenue),
      SUM(SUM(product_revenue)) OVER ()
    ),
    2
  ) AS revenue_share_pct

FROM ranked_categories

GROUP BY category_group

ORDER BY
  CASE category_group
    WHEN 'Top 5' THEN 1
    WHEN 'Top 6 - 10' THEN 2
    WHEN 'All Other Categories' THEN 3
  END;


-- Query 5: Compare category order volume and revenue efficiency

WITH category_performance AS (
  SELECT
    COALESCE(
      pct.string_field_1,
      p.product_category_name,
      'Unknown'
    ) AS product_category,

    COUNT(DISTINCT oi.order_id) AS orders,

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

  orders,

  ROUND(product_revenue, 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      product_revenue,
      orders
    ),
    2
  ) AS avg_revenue_per_order

FROM category_performance

ORDER BY avg_revenue_per_order DESC;

