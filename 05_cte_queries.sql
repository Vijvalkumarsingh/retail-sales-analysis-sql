-- =====================================================================
-- Retail Sales Analysis — CTEs (Common Table Expressions)
-- File: 05_cte_queries.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- Q7: Monthly revenue per store, ranked within each month
-- Business use: track which store leads each month over time
-- ---------------------------------------------------------------------
WITH monthly_store_revenue AS (
    SELECT
        st.store_name,
        DATE_FORMAT(s.sale_date, '%Y-%m')                                    AS sale_month,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2)  AS monthly_revenue
    FROM      sales s
    JOIN      stores   st ON s.store_id   = st.store_id
    JOIN      products p  ON s.product_id = p.product_id
    GROUP BY  st.store_name, sale_month
)
SELECT
    store_name,
    sale_month,
    monthly_revenue,
    RANK() OVER (PARTITION BY sale_month ORDER BY monthly_revenue DESC) AS store_rank
FROM  monthly_store_revenue
ORDER BY sale_month, store_rank;

-- ---------------------------------------------------------------------
-- Q8: Categories above vs below company average revenue
-- Business use: flag underperforming categories for strategic review
-- ---------------------------------------------------------------------
WITH category_revenue AS (
    SELECT
        cat.category_name,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue
    FROM      sales s
    JOIN      products   p   ON s.product_id  = p.product_id
    JOIN      categories cat ON p.category_id = cat.category_id
    GROUP BY  cat.category_name
),
company_avg AS (
    SELECT ROUND(AVG(total_revenue), 2) AS avg_revenue
    FROM   category_revenue
)
SELECT
    cr.category_name,
    cr.total_revenue,
    ca.avg_revenue,
    CASE WHEN cr.total_revenue > ca.avg_revenue
         THEN 'Above Average'
         ELSE 'Below Average'
    END AS performance_flag
FROM  category_revenue cr
CROSS JOIN company_avg ca
ORDER BY cr.total_revenue DESC;

-- ---------------------------------------------------------------------
-- Q9: Customer segmentation into VIP / Medium / Low spend tiers
-- Business use: personalise marketing by customer value tier
-- ---------------------------------------------------------------------
WITH customer_spend AS (
    SELECT
        CONCAT(c.first_name, ' ', c.last_name)                              AS customer_name,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_spend
    FROM      sales s
    JOIN      customers c ON s.customer_id = c.customer_id
    JOIN      products  p ON s.product_id  = p.product_id
    GROUP BY  c.customer_id, c.first_name, c.last_name
),
ranked AS (
    SELECT *,
        NTILE(10) OVER (ORDER BY total_spend DESC) AS spend_decile
    FROM customer_spend
)
SELECT
    customer_name,
    total_spend,
    CASE WHEN spend_decile = 1  THEN 'VIP'
         WHEN spend_decile <= 3 THEN 'Medium'
         ELSE                        'Low'
    END AS customer_tier
FROM  ranked
ORDER BY total_spend DESC;
