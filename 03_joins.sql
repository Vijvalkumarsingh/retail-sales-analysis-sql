-- =====================================================================
-- Retail Sales Analysis — SQL Joins
-- File: 03_joins.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- Q1: Master JOIN — all 6 tables in one query
-- Shows every sale with customer, product, category, store and revenue
-- ---------------------------------------------------------------------
SELECT
    s.sale_id,
    s.sale_date,
    CONCAT(c.first_name, ' ', c.last_name)                              AS customer_name,
    p.product_name,
    cat.category_name,
    st.store_name,
    st.city                                                              AS store_city,
    e.employee_name,
    s.quantity,
    p.unit_price,
    s.discount_pct,
    ROUND(s.quantity * p.unit_price * (1 - s.discount_pct / 100), 2)   AS revenue
FROM       sales s
JOIN       customers  c   ON s.customer_id  = c.customer_id
JOIN       products   p   ON s.product_id   = p.product_id
JOIN       categories cat ON p.category_id  = cat.category_id
JOIN       stores     st  ON s.store_id     = st.store_id
JOIN       employees  e   ON s.employee_id  = e.employee_id
ORDER BY   s.sale_date DESC
LIMIT 20;

-- ---------------------------------------------------------------------
-- Q2: Customers who have NEVER made a purchase (LEFT JOIN + NULL filter)
-- Business use: target these customers with a re-engagement campaign
-- ---------------------------------------------------------------------
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    c.city,
    c.signup_date
FROM      customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE     s.sale_id IS NULL;

-- ---------------------------------------------------------------------
-- Q3: Employees who sold products across more than one category
-- Business use: identify versatile staff for training or promotion
-- ---------------------------------------------------------------------
SELECT
    e.employee_name,
    st.store_name,
    COUNT(DISTINCT cat.category_id)                                         AS categories_sold,
    GROUP_CONCAT(DISTINCT cat.category_name ORDER BY cat.category_name)     AS category_list
FROM      sales s
JOIN      employees  e   ON s.employee_id  = e.employee_id
JOIN      stores     st  ON s.store_id     = st.store_id
JOIN      products   p   ON s.product_id   = p.product_id
JOIN      categories cat ON p.category_id  = cat.category_id
GROUP BY  e.employee_id, e.employee_name, st.store_name
HAVING    COUNT(DISTINCT cat.category_id) > 1
ORDER BY  categories_sold DESC;
