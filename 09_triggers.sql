-- =====================================================================
-- Retail Sales Analysis — Triggers
-- File: 09_triggers.sql
-- =====================================================================
USE retail_sales_db;

-- ---------------------------------------------------------------------
-- First: Create the audit log table to store trigger records
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS sales_audit_log (
    log_id        INT AUTO_INCREMENT PRIMARY KEY,
    sale_id       INT,
    sale_date     DATE,
    customer_id   INT,
    product_id    INT,
    quantity      INT,
    action_type   VARCHAR(10),
    action_time   DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------
-- Trigger 1: Auto log every new sale into audit table
-- Fires: AFTER every INSERT on the sales table
-- Purpose: Maintain a complete audit trail of all sales activity
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS after_sale_insert;

DELIMITER $$

CREATE TRIGGER after_sale_insert
AFTER INSERT ON sales
FOR EACH ROW
BEGIN
    INSERT INTO sales_audit_log (
        sale_id,
        sale_date,
        customer_id,
        product_id,
        quantity,
        action_type
    )
    VALUES (
        NEW.sale_id,
        NEW.sale_date,
        NEW.customer_id,
        NEW.product_id,
        NEW.quantity,
        'INSERT'
    );
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Trigger 2: Block any sale with discount greater than 50%
-- Fires: BEFORE every INSERT on the sales table
-- Purpose: Protect data integrity — no sale can have over 50% discount
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS before_sale_insert;

DELIMITER $$

CREATE TRIGGER before_sale_insert
BEFORE INSERT ON sales
FOR EACH ROW
BEGIN
    IF NEW.discount_pct > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Discount cannot exceed 50%';
    END IF;
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Test Trigger 1: Insert a valid sale and check audit log
-- ---------------------------------------------------------------------
-- SET SQL_SAFE_UPDATES = 0;
-- DELETE FROM sales_audit_log;
--
-- INSERT INTO sales (sale_date, customer_id, product_id, store_id, employee_id, quantity, discount_pct)
-- VALUES ('2024-12-31', 2, 3, 1, 1, 3, 5);
--
-- SELECT * FROM sales_audit_log;
-- SET SQL_SAFE_UPDATES = 1;

-- ---------------------------------------------------------------------
-- Test Trigger 2: Try inserting a sale with 60% discount — should fail
-- Expected error: Error Code 1644. Discount cannot exceed 50%
-- ---------------------------------------------------------------------
-- INSERT INTO sales (sale_date, customer_id, product_id, store_id, employee_id, quantity, discount_pct)
-- VALUES ('2024-12-31', 1, 1, 1, 1, 2, 60);
