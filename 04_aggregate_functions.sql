-- =====================================================================
-- Retail Sales Analysis — Aggregate Functions
-- File: 04_aggregate_functions.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- Q4: Total revenue, units sold and transactions per store
-- Business use: compare store performance across all regions
-- ---------------------------------------------------------------------
SELECT
    st.store_name,
    st.region,
    COUNT(s.sale_id)                                                        AS total_transactions,
    SUM(s.quantity)                                                         AS total_units_sold,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2)    AS total_revenue,
    ROUND(AVG(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2)    AS avg_order_value
FROM      sales s
JOIN      stores   st ON s.store_id   = st.store_id
JOIN      products p  ON s.product_id = p.product_id
GROUP BY  st.store_id, st.store_name, st.region
ORDER BY  total_revenue DESC;

-- ---------------------------------------------------------------------
-- Q5: Top 5 products by total revenue
-- Business use: identify best-selling products to prioritise in stock
-- ---------------------------------------------------------------------
SELECT
    p.product_name,
    cat.category_name,
    SUM(s.quantity)                                                         AS total_units_sold,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2)    AS total_revenue
FROM      sales s
JOIN      products   p   ON s.product_id  = p.product_id
JOIN      categories cat ON p.category_id = cat.category_id
GROUP BY  p.product_id, p.product_name, cat.category_name
ORDER BY  total_revenue DESC
LIMIT 5;

-- ---------------------------------------------------------------------
-- Q6: Top 10 customers by lifetime spend
-- Business use: identify VIP customers for loyalty programmes
-- ---------------------------------------------------------------------
SELECT
    CONCAT(c.first_name, ' ', c.last_name)                                 AS customer_name,
    c.city,
    c.state,
    COUNT(s.sale_id)                                                        AS total_orders,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2)    AS lifetime_spend
FROM      sales s
JOIN      customers c ON s.customer_id = c.customer_id
JOIN      products  p ON s.product_id  = p.product_id
GROUP BY  c.customer_id, c.first_name, c.last_name, c.city, c.state
ORDER BY  lifetime_spend DESC
LIMIT 10;
