-- =====================================================================
-- Retail Sales Analysis — Window Functions
-- File: 06_window_functions.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- Q10: Cumulative running total of revenue per store over time
-- Business use: visualise each store's revenue growth trajectory
-- ---------------------------------------------------------------------
SELECT
    st.store_name,
    s.sale_date,
    ROUND(s.quantity * p.unit_price * (1 - s.discount_pct/100), 2)     AS daily_sale,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100))
        OVER (PARTITION BY st.store_id ORDER BY s.sale_date
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2)     AS running_total
FROM      sales s
JOIN      stores   st ON s.store_id   = st.store_id
JOIN      products p  ON s.product_id = p.product_id
ORDER BY  st.store_name, s.sale_date;

-- ---------------------------------------------------------------------
-- Q11: Month-over-month revenue growth % using LAG()
-- Business use: identify revenue trends and seasonal patterns
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_FORMAT(s.sale_date, '%Y-%m')                                    AS sale_month,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2)  AS revenue
    FROM      sales s
    JOIN      products p ON s.product_id = p.product_id
    GROUP BY  sale_month
)
SELECT
    sale_month,
    revenue,
    LAG(revenue) OVER (ORDER BY sale_month)             AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY sale_month))
        / LAG(revenue) OVER (ORDER BY sale_month) * 100
    , 2)                                                AS mom_growth_pct
FROM  monthly
ORDER BY sale_month;

-- ---------------------------------------------------------------------
-- Q12: Product ranking within each category by revenue
-- Uses both RANK() and DENSE_RANK() to show the difference
-- Business use: find the star product in each category
-- ---------------------------------------------------------------------
WITH product_revenue AS (
    SELECT
        cat.category_id,
        cat.category_name,
        p.product_name,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue
    FROM      sales s
    JOIN      products   p   ON s.product_id  = p.product_id
    JOIN      categories cat ON p.category_id = cat.category_id
    GROUP BY  cat.category_id, cat.category_name, p.product_id, p.product_name
)
SELECT
    category_name,
    product_name,
    total_revenue,
    RANK()       OVER (PARTITION BY category_id ORDER BY total_revenue DESC) AS revenue_rank,
    DENSE_RANK() OVER (PARTITION BY category_id ORDER BY total_revenue DESC) AS dense_revenue_rank
FROM  product_revenue
ORDER BY category_name, revenue_rank;
