USE RetailFulfilmentDB;

-- Cursor-Based Procedure with NOT FOUND Handler
-- Walks orders pending > 3 days and inserts a follow-up row
DELIMITER //

DROP PROCEDURE IF EXISTS sp_flag_pending_orders_cursor //

CREATE PROCEDURE sp_flag_pending_orders_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_order_id INT;
    DECLARE v_customer VARCHAR(80);
    DECLARE v_days_pending INT;

    DECLARE cur_pending CURSOR FOR
        SELECT order_id, customer_name, DATEDIFF(CURDATE(), order_date)
        FROM orders
        WHERE status = 'Pending'
          AND DATEDIFF(CURDATE(), order_date) > 3;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_pending;

    read_loop: LOOP
        FETCH cur_pending INTO v_order_id, v_customer, v_days_pending;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO followup_logs (order_id, note)
        VALUES (
            v_order_id,
            CONCAT('[Cursor] Follow up with ', v_customer, ' - pending for ', v_days_pending, ' days.')
        );
    END LOOP;

    CLOSE cur_pending;
END //

DELIMITER ;

-- Run Cursor Procedure & verify
CALL sp_flag_pending_orders_cursor();
SELECT * FROM followup_logs;


-- Set-Based Rewrite (Same logic in a single SQL statement)
TRUNCATE TABLE followup_logs;

INSERT INTO followup_logs (order_id, note)
SELECT 
    order_id,
    CONCAT('[Set-Based] Follow up with ', customer_name, ' - pending for ', DATEDIFF(CURDATE(), order_date), ' days.')
FROM orders
WHERE status = 'Pending'
  AND DATEDIFF(CURDATE(), order_date) > 3;

SELECT * FROM followup_logs;