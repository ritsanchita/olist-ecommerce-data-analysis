-- Query 1: Analyze seller sales overview

SELECT
  COUNT(DISTINCT oi.seller_id) AS active_sellers,

  COUNT(DISTINCT oi.order_id) AS delivered_orders,

  ROUND(
    SAFE_DIVIDE(
      COUNT(DISTINCT oi.order_id),
      COUNT(DISTINCT oi.seller_id)
    ),
    2
  ) AS avg_orders_per_seller,

  ROUND(SUM(oi.price), 2) AS product_revenue

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered';


-- Query 2: Analyze top sellers by product revenue

SELECT
  oi.seller_id,

  COUNT(DISTINCT oi.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT oi.order_id)
    ),
    2
  ) AS avg_revenue_per_order

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id

ORDER BY product_revenue DESC

LIMIT 15;


-- Query 3: Analyze top sellers by delivered order volume

SELECT
  oi.seller_id,

  COUNT(DISTINCT oi.order_id) AS delivered_orders,

  COUNT(*) AS units_sold,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT oi.order_id)
    ),
    2
  ) AS avg_revenue_per_order

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id

ORDER BY delivered_orders DESC

LIMIT 15;


-- Query 4: Analyze seller distribution and revenue by state

SELECT
  s.seller_state,

  COUNT(DISTINCT oi.seller_id) AS active_sellers,

  COUNT(DISTINCT oi.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT oi.seller_id)
    ),
    2
  ) AS avg_revenue_per_seller

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

JOIN `olist-data-analysis-2026.olist_raw.sellers` s
  ON oi.seller_id = s.seller_id

WHERE o.order_status = 'delivered'

GROUP BY s.seller_state

ORDER BY product_revenue DESC;


-- Query 5: Analyze seller distribution and revenue by city

SELECT
  s.seller_city,
  s.seller_state,

  COUNT(DISTINCT oi.seller_id) AS active_sellers,

  COUNT(DISTINCT oi.order_id) AS delivered_orders,

  ROUND(SUM(oi.price), 2) AS product_revenue,

  ROUND(
    SAFE_DIVIDE(
      SUM(oi.price),
      COUNT(DISTINCT oi.seller_id)
    ),
    2
  ) AS avg_revenue_per_seller

FROM `olist-data-analysis-2026.olist_raw.order_items` oi

JOIN `olist-data-analysis-2026.olist_raw.orders` o
  ON oi.order_id = o.order_id

JOIN `olist-data-analysis-2026.olist_raw.sellers` s
  ON oi.seller_id = s.seller_id

WHERE o.order_status = 'delivered'

GROUP BY
  s.seller_city,
  s.seller_state

ORDER BY product_revenue DESC

LIMIT 15;


-- Query 6: Analyze seller revenue distribution

WITH seller_revenue AS (
  SELECT
    oi.seller_id,
    SUM(oi.price) AS product_revenue
  FROM `olist-data-analysis-2026.olist_raw.order_items` oi
  JOIN `olist-data-analysis-2026.olist_raw.orders` o
    ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY oi.seller_id
)

SELECT
  CASE
    WHEN product_revenue < 1000 THEN 'Under 1K'
    WHEN product_revenue < 5000 THEN '1K - 5K'
    WHEN product_revenue < 10000 THEN '5K - 10K'
    WHEN product_revenue < 50000 THEN '10K - 50K'
    WHEN product_revenue < 100000 THEN '50K - 100K'
    ELSE '100K+'
  END AS revenue_group,

  COUNT(*) AS sellers,

  ROUND(
    100 * SAFE_DIVIDE(
      COUNT(*),
      SUM(COUNT(*)) OVER ()
    ),
    2
  ) AS seller_share_pct

FROM seller_revenue

GROUP BY revenue_group

ORDER BY
  CASE revenue_group
    WHEN 'Under 1K' THEN 1
    WHEN '1K - 5K' THEN 2
    WHEN '5K - 10K' THEN 3
    WHEN '10K - 50K' THEN 4
    WHEN '50K - 100K' THEN 5
    WHEN '100K+' THEN 6
  END;


-- Query 7: Analyze revenue contribution by seller segment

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

seller_segments AS (
  SELECT
    seller_id,
    product_revenue,
    CASE
      WHEN product_revenue < 1000 THEN 'Under 1K'
      WHEN product_revenue < 5000 THEN '1K - 5K'
      WHEN product_revenue < 10000 THEN '5K - 10K'
      WHEN product_revenue < 50000 THEN '10K - 50K'
      WHEN product_revenue < 100000 THEN '50K - 100K'
      ELSE '100K+'
    END AS revenue_group
  FROM seller_revenue
)

SELECT
  revenue_group,

  COUNT(*) AS sellers,

  ROUND(SUM(product_revenue), 2) AS total_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(product_revenue),
      SUM(SUM(product_revenue)) OVER ()
    ),
    2
  ) AS revenue_share_pct

FROM seller_segments

GROUP BY revenue_group

ORDER BY
  CASE revenue_group
    WHEN 'Under 1K' THEN 1
    WHEN '1K - 5K' THEN 2
    WHEN '5K - 10K' THEN 3
    WHEN '10K - 50K' THEN 4
    WHEN '50K - 100K' THEN 5
    WHEN '100K+' THEN 6
  END;


-- Query 8: Analyze top seller revenue concentration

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

ranked_sellers AS (
  SELECT
    seller_id,
    product_revenue,

    ROW_NUMBER() OVER (
      ORDER BY product_revenue DESC
    ) AS seller_rank

  FROM seller_revenue
),

total_revenue AS (
  SELECT
    SUM(product_revenue) AS total_revenue
  FROM seller_revenue
)

SELECT
  rs.seller_rank,
  rs.seller_id,

  ROUND(rs.product_revenue, 2) AS product_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      rs.product_revenue,
      tr.total_revenue
    ),
    2
  ) AS revenue_share_pct

FROM ranked_sellers rs

CROSS JOIN total_revenue tr

WHERE rs.seller_rank <= 100

ORDER BY rs.seller_rank;


-- Query 9: Analyze cumulative revenue contribution of top sellers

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

ranked_sellers AS (
  SELECT
    seller_id,
    product_revenue,

    ROW_NUMBER() OVER (
      ORDER BY product_revenue DESC
    ) AS seller_rank

  FROM seller_revenue
),

total_revenue AS (
  SELECT
    SUM(product_revenue) AS total_revenue
  FROM seller_revenue
)

SELECT
  rs.seller_rank,
  rs.seller_id,

  ROUND(rs.product_revenue, 2) AS product_revenue,

  ROUND(
    SUM(rs.product_revenue) OVER (
      ORDER BY rs.seller_rank
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ),
    2
  ) AS cumulative_revenue,

  ROUND(
    100 * SAFE_DIVIDE(
      SUM(rs.product_revenue) OVER (
        ORDER BY rs.seller_rank
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
      ),
      tr.total_revenue
    ),
    2
  ) AS cumulative_revenue_share_pct

FROM ranked_sellers rs

CROSS JOIN total_revenue tr

WHERE rs.seller_rank <= 100

ORDER BY rs.seller_rank;


