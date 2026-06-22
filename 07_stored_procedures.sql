-- =====================================================================
-- Retail Sales Analysis — Stored Procedures
-- File: 07_stored_procedures.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- Procedure 1: Get revenue report for all stores
-- Usage: CALL get_store_revenue();
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS get_store_revenue;

DELIMITER $$

CREATE PROCEDURE get_store_revenue()
BEGIN
    SELECT
        st.store_name,
        st.region,
        COUNT(s.sale_id)                                                     AS total_transactions,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue
    FROM      sales s
    JOIN      stores   st ON s.store_id   = st.store_id
    JOIN      products p  ON s.product_id = p.product_id
    GROUP BY  st.store_id, st.store_name, st.region
    ORDER BY  total_revenue DESC;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Procedure 2: Get sales breakdown for a specific category
-- Usage: CALL get_sales_by_category('Electronics');
--        CALL get_sales_by_category('Clothing');
--        CALL get_sales_by_category('Beauty');
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS get_sales_by_category;

DELIMITER $$

CREATE PROCEDURE get_sales_by_category(IN cat_name VARCHAR(50))
BEGIN
    SELECT
        cat.category_name,
        p.product_name,
        COUNT(s.sale_id)                                                     AS total_transactions,
        SUM(s.quantity)                                                      AS total_units_sold,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue
    FROM      sales s
    JOIN      products   p   ON s.product_id  = p.product_id
    JOIN      categories cat ON p.category_id = cat.category_id
    WHERE     cat.category_name = cat_name
    GROUP BY  cat.category_name, p.product_id, p.product_name
    ORDER BY  total_revenue DESC;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Procedure 3: Get customer report for a specific city with tier
-- Usage: CALL get_customer_report('Dallas');
--        CALL get_customer_report('Chicago');
--        CALL get_customer_report('Boston');
-- ---------------------------------------------------------------------
DROP PROCEDURE IF EXISTS get_customer_report;

DELIMITER $$

CREATE PROCEDURE get_customer_report(IN city_name VARCHAR(50))
BEGIN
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
    WHERE     c.city = city_name
    GROUP BY  c.customer_id, c.first_name, c.last_name, c.city, c.state
    ORDER BY  lifetime_spend DESC;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Test all procedures
-- ---------------------------------------------------------------------
-- CALL get_store_revenue();
-- CALL get_sales_by_category('Electronics');
-- CALL get_customer_report('Dallas');
