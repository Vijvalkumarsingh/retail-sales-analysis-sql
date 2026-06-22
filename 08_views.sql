-- =====================================================================
-- Retail Sales Analysis — Views
-- File: 08_views.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- View 1: Full sales detail — all 6 tables joined into one view
-- Usage: SELECT * FROM vw_sales_detail WHERE category_name = 'Electronics';
--        SELECT * FROM vw_sales_detail WHERE store_name = 'North Plaza';
--        SELECT * FROM vw_sales_detail WHERE revenue > 500;
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_sales_detail;

CREATE VIEW vw_sales_detail AS
SELECT
    s.sale_id,
    s.sale_date,
    CONCAT(c.first_name, ' ', c.last_name)                              AS customer_name,
    c.city,
    p.product_name,
    cat.category_name,
    st.store_name,
    st.region,
    s.quantity,
    p.unit_price,
    s.discount_pct,
    ROUND(s.quantity * p.unit_price * (1 - s.discount_pct/100), 2)     AS revenue
FROM       sales s
JOIN       customers  c   ON s.customer_id = c.customer_id
JOIN       products   p   ON s.product_id  = p.product_id
JOIN       categories cat ON p.category_id = cat.category_id
JOIN       stores     st  ON s.store_id    = st.store_id;

-- ---------------------------------------------------------------------
-- View 2: Store performance summary
-- Usage: SELECT * FROM vw_store_performance ORDER BY total_revenue DESC;
--        SELECT * FROM vw_store_performance WHERE region = 'Midwest';
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_store_performance;

CREATE VIEW vw_store_performance AS
SELECT
    st.store_name,
    st.region,
    COUNT(s.sale_id)                                                     AS total_transactions,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue,
    ROUND(AVG(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS avg_order_value
FROM      sales s
JOIN      stores   st ON s.store_id   = st.store_id
JOIN      products p  ON s.product_id = p.product_id
GROUP BY  st.store_id, st.store_name, st.region;

-- ---------------------------------------------------------------------
-- View 3: Customer lifetime value with tier segmentation
-- Usage: SELECT * FROM vw_customer_value WHERE customer_tier = 'VIP';
--        SELECT * FROM vw_customer_value WHERE city = 'Dallas';
--        SELECT * FROM vw_customer_value ORDER BY lifetime_spend DESC;
-- ---------------------------------------------------------------------
DROP VIEW IF EXISTS vw_customer_value;

CREATE VIEW vw_customer_value AS
SELECT
    CONCAT(c.first_name, ' ', c.last_name)                              AS customer_name,
    c.city,
    c.state,
    COUNT(s.sale_id)                                                     AS total_orders,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS lifetime_spend,
    CASE
        WHEN SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)) > 2000 THEN 'VIP'
        WHEN SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)) > 1500 THEN 'Medium'
        ELSE 'Low'
    END AS customer_tier
FROM      sales s
JOIN      customers c ON s.customer_id = c.customer_id
JOIN      products  p ON s.product_id  = p.product_id
GROUP BY  c.customer_id, c.first_name, c.last_name, c.city, c.state;

-- ---------------------------------------------------------------------
-- Test all views
-- ---------------------------------------------------------------------
-- SELECT * FROM vw_sales_detail WHERE category_name = 'Electronics';
-- SELECT * FROM vw_store_performance ORDER BY total_revenue DESC;
-- SELECT * FROM vw_customer_value WHERE customer_tier = 'VIP';
