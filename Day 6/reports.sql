USE RetailSalesDB;

-- Q1. Top-5 Products by Revenue (with ROUND)
SELECT 
    p.product_id,
    UPPER(p.product_name) AS product_name,
    p.category,
    SUM(oi.quantity) AS total_units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 5;


-- Q2. Month-wise Sales (with DATE_FORMAT & ROUND)
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- Q3. Customers with More Than 3 Orders (HAVING + CONCAT + UPPER)
SELECT 
    c.customer_id,
    UPPER(CONCAT(c.first_name, ' ', c.last_name)) AS customer_name,
    c.city,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.city
HAVING COUNT(o.order_id) > 3;


-- Q4. Average Basket Value per City (Subquery + UPPER + ROUND)
SELECT 
    UPPER(city) AS city_name,
    COUNT(order_id) AS total_orders,
    ROUND(AVG(order_total), 2) AS avg_basket_value
FROM (
    SELECT 
        o.order_id,
        c.city,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, c.city
) AS order_totals
GROUP BY city
ORDER BY avg_basket_value DESC;


-- Q5. Orders Without Payment (LEFT JOIN + CONCAT + DATEDIFF)
SELECT 
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    DATE_FORMAT(o.order_date, '%d-%b-%Y') AS formatted_order_date,
    DATEDIFF(o.delivery_date, o.order_date) AS delivery_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;


-- Q6. Customers with No Orders (LEFT JOIN)
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


-- Q7. Product-Category Revenue Share % (ROUND)
SELECT 
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
    ROUND(
        (SUM(oi.quantity * oi.unit_price) / 
        (SELECT SUM(quantity * unit_price) FROM order_items)) * 100, 
        2
    ) AS revenue_share_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY revenue_share_pct DESC;


-- Q8. Day with the Highest Sales (DATE_FORMAT + ROUND)
SELECT 
    DATE_FORMAT(o.order_date, '%d-%b-%Y') AS peak_sales_day,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS daily_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;


-- TASK 3: NULL Behaviour in COUNT(*), COUNT(col), SUM, AVG
SELECT 
    COUNT(*) AS total_orders_all_rows,
    COUNT(discount) AS orders_with_discount_non_null,
    SUM(discount) AS total_discount_sum,
    ROUND(AVG(discount), 2) AS avg_ignoring_nulls,
    ROUND(AVG(COALESCE(discount, 0)), 2) AS avg_treating_null_as_zero
FROM orders;