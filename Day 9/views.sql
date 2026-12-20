USE RetailFulfilmentDB;

-- 1. View: vw_order_summary (Hides cost_price and supplier_name)
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT 
    o.order_id,
    o.customer_name,
    o.order_date,
    o.status,
    p.product_name,
    ol.quantity,
    ol.unit_price,
    (ol.quantity * ol.unit_price) AS line_total
FROM orders o
JOIN order_lines ol ON o.order_id = ol.order_id
JOIN products p ON ol.product_id = p.product_id;

SELECT * FROM vw_order_summary;


-- 2. View: vw_low_stock (Products at or below reorder level)
CREATE OR REPLACE VIEW vw_low_stock AS
SELECT 
    product_id,
    product_name,
    stock_qty,
    reorder_level
FROM products
WHERE stock_qty <= reorder_level;

SELECT * FROM vw_low_stock;

-- 3. Updatable View with WITH CHECK OPTION
CREATE OR REPLACE VIEW vw_pending_orders AS
SELECT 
    order_id,
    customer_name,
    order_date,
    status
FROM orders
WHERE status = 'Pending'
WITH CHECK OPTION;

-- Valid UPDATE (status remains 'Pending' -> Succeeds)
UPDATE vw_pending_orders
SET customer_name = 'Kishor K.'
WHERE order_id = 1;

SELECT * FROM vw_pending_orders;

-- Failing UPDATE (violates WITH CHECK OPTION -> Error 1369: CHECK OPTION failed)
UPDATE vw_pending_orders
SET status = 'Shipped'
WHERE order_id = 1;