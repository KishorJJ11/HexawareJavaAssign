USE RetailFulfilmentDB;

-- sp_place_order (IN/OUT, Transaction, Handler, SIGNAL 45000)
DELIMITER //

DROP PROCEDURE IF EXISTS sp_place_order //

CREATE PROCEDURE sp_place_order(
    IN  p_customer_name VARCHAR(80),
    IN  p_product_id    INT,
    IN  p_qty           INT,
    OUT p_order_id      INT
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);

    -- Rollback automatically on any SQL error and pass the error to the caller
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Lock the product row and fetch current stock & price
    SELECT stock_qty, selling_price
    INTO v_stock, v_price
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    -- Validate product existence and stock (Task 5: Business error with SIGNAL)
    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business Error: Product does not exist.';
    ELSEIF p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business Error: Quantity must be greater than zero.';
    ELSEIF v_stock < p_qty THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business Error: Insufficient stock to fulfil this order.';
    END IF;

    -- 1. Insert Order
    INSERT INTO orders (customer_name, order_date, status)
    VALUES (p_customer_name, CURDATE(), 'Pending');

    SET p_order_id = LAST_INSERT_ID();

    -- 2. Insert Order Line
    INSERT INTO order_lines (order_id, product_id, quantity, unit_price)
    VALUES (p_order_id, p_product_id, p_qty, v_price);

    -- 3. Deduct Stock
    UPDATE products
    SET stock_qty = stock_qty - p_qty
    WHERE product_id = p_product_id;

    COMMIT;
END //

DELIMITER ;

-- Valid Order (OUT parameter returns the new order_id)
CALL sp_place_order('Vikram Raj', 1, 3, @new_order_id);
SELECT @new_order_id AS CreatedOrderID;
SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 1;

-- (Task 5): Deliberate Business Error (Requesting 500 units -> triggers SIGNAL 45000)
-- Caller sees: Error Code: 1644. Business Error: Insufficient stock to fulfil this order.
CALL sp_place_order('Meera Reddy', 2, 500, @failed_order_id);


-- Stored Function fn_order_total_with_tax
DELIMITER //

DROP FUNCTION IF EXISTS fn_order_total_with_tax //

CREATE FUNCTION fn_order_total_with_tax(
    p_order_id INT,
    p_tax_rate DECIMAL(5,2)
)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_subtotal DECIMAL(12,2);

    SELECT COALESCE(SUM(quantity * unit_price), 0.00)
    INTO v_subtotal
    FROM order_lines
    WHERE order_id = p_order_id;

    RETURN ROUND(v_subtotal * (1 + p_tax_rate / 100), 2);
END //

DELIMITER ;

-- Use the function inside a SELECT (18% GST)
SELECT 
    o.order_id,
    o.customer_name,
    o.order_date,
    o.status,
    fn_order_total_with_tax(o.order_id, 18.00) AS total_with_18pct_tax
FROM orders o
ORDER BY o.order_id;