-- ============================================
-- BUSINESS INTELLIGENCE QUERIES (CO3)
-- ============================================

-- 1. SALES TREND (MONTHLY)
WITH monthly_sales AS (
    SELECT 
        DATE_TRUNC('month', o.order_date) AS month,
        SUM(p.amount) AS total_revenue
    FROM orders o
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.status = 'SUCCESS'
    GROUP BY month
)
SELECT 
    month,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY month) AS previous_month,
    (total_revenue - LAG(total_revenue) OVER (ORDER BY month)) AS growth
FROM monthly_sales
ORDER BY month;

-- 2. TOP PRODUCTS (RANKING)
WITH product_sales AS (
    SELECT 
        p.product_id,
        p.name,
        SUM(oi.quantity) AS total_sold
    FROM products p
    JOIN order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.name
)
SELECT *,
       RANK() OVER (ORDER BY total_sold DESC) AS rank
FROM product_sales;

-- 3. CUSTOMER BEHAVIOR
SELECT 
    u.user_id,
    u.name,
    COUNT(o.order_id) AS total_orders,
    SUM(pay.amount) AS total_spent,
    AVG(pay.amount) AS avg_order_value
FROM users u
JOIN orders o ON u.user_id = o.user_id
JOIN payments pay ON o.order_id = pay.order_id
WHERE pay.status = 'SUCCESS'
GROUP BY u.user_id, u.name
ORDER BY total_spent DESC;

-- 4. RUNNING TOTAL REVENUE
SELECT 
    o.order_date,
    SUM(p.amount) OVER (ORDER BY o.order_date) AS running_total
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE p.status = 'SUCCESS';

-- 5. TOP CUSTOMERS (DENSE RANK)
SELECT 
    u.user_id,
    u.name,
    SUM(p.amount) AS total_spent,
    DENSE_RANK() OVER (ORDER BY SUM(p.amount) DESC) AS rank
FROM users u
JOIN orders o ON u.user_id = o.user_id
JOIN payments p ON o.order_id = p.order_id
WHERE p.status = 'SUCCESS'
GROUP BY u.user_id, u.name;

-- 6. JSONB ANALYTICS
SELECT 
    attributes->>'brand' AS brand,
    COUNT(*) AS total_products
FROM products
GROUP BY brand;

-- 7. PERFORMANCE CHECK
EXPLAIN ANALYZE
SELECT * FROM orders WHERE user_id = 1;