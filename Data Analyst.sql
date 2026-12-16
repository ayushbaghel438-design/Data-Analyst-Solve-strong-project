Create Database SalesDataAnalyst
use SalesDataAnalyst

SELECT 'customers'   AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products',    COUNT(*) FROM products
UNION ALL SELECT 'orders',      COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;


select table_name, column_name, data_type
from information_schema.columns
order by table_name, ordinal_position;

SELECT COUNT(*) AS orphan_orders
FROM order_items oi LEFT JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS orphan_products
FROM order_items oi LEFT JOIN products p ON p.product_id = oi.product_id
WHERE p.product_id IS NULL;

SELECT COUNT(*) AS orphan_customers
FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

SELECT order_id, COUNT(*) AS cnt FROM orders GROUP BY order_id HAVING COUNT(*) > 1;

SELECT
  SUM(CASE WHEN quantity     IS NULL THEN 1 ELSE 0 END) AS null_qty,
  SUM(CASE WHEN unit_price   IS NULL THEN 1 ELSE 0 END) AS null_price,
  SUM(CASE WHEN discount_pct IS NULL THEN 1 ELSE 0 END) AS null_discount
FROM order_items;

Go
CREATE OR ALTER VIEW vw_sales AS
SELECT
    o.order_id,
    CAST(o.order_date AS DATE)                      AS order_date,
    YEAR(CAST(o.order_date AS DATE))                AS order_year,
    MONTH(CAST(o.order_date AS DATE))               AS order_month,
    CONVERT(CHAR(7), CAST(o.order_date AS DATE), 120) AS year_month,
    o.order_status,
    o.payment_method,
    c.customer_id,
    c.customer_name,
    c.city,
    c.region,
    c.customer_segment,
    p.product_id,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    oi.quantity * oi.unit_price                              AS gross_sales,
    oi.quantity * oi.unit_price * (1 - oi.discount_pct)      AS net_sales
FROM order_items oi
JOIN orders    o ON o.order_id    = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = oi.product_id;
Go

SELECT COUNT(*) AS rows_in_view, COUNT(DISTINCT order_id) AS unique_orders FROM vw_sales; 

SELECT
    SUM(net_sales)                              AS net_revenue,     
    COUNT(DISTINCT order_id)                    AS delivered_orders,
    SUM(quantity)                               AS units_sold,      
    SUM(net_sales) / COUNT(DISTINCT order_id)   AS avg_order_value  
FROM vw_sales
WHERE order_status = 'Delivered';

SELECT
    order_status,
    COUNT(*)                                                  AS orders,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;   

SELECT order_status, SUM(net_sales) AS value_of_items
FROM vw_sales
GROUP BY order_status;

WITH monthly AS (
    SELECT year_month,
           SUM(net_sales)           AS revenue,
           COUNT(DISTINCT order_id) AS orders
    FROM vw_sales
    WHERE order_status = 'Delivered'
    GROUP BY year_month
)
SELECT
    year_month,
    revenue,
    orders,
    LAG(revenue) OVER (ORDER BY year_month)                                   AS prev_month_revenue,
    CAST(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year_month))
         / NULLIF(LAG(revenue) OVER (ORDER BY year_month), 0) AS DECIMAL(6,1)) AS mom_pct,
    SUM(revenue) OVER (ORDER BY year_month ROWS UNBOUNDED PRECEDING)          AS running_total
FROM monthly
ORDER BY year_month;


SELECT order_year, SUM(net_sales) AS revenue_jan_may
FROM vw_sales
WHERE order_status = 'Delivered' AND order_month <= 5
GROUP BY order_year
ORDER BY order_year;

SELECT region,
       SUM(net_sales) AS revenue,
       CAST(100.0 * SUM(net_sales) / SUM(SUM(net_sales)) OVER () AS DECIMAL(5,1)) AS share_pct
FROM vw_sales WHERE order_status = 'Delivered'
GROUP BY region ORDER BY revenue DESC;  

SELECT category,
       SUM(net_sales) AS revenue,
       SUM(quantity)  AS units,
       CAST(100.0 * SUM(net_sales) / SUM(SUM(net_sales)) OVER () AS DECIMAL(5,1)) AS share_pct
FROM vw_sales WHERE order_status = 'Delivered'
GROUP BY category ORDER BY revenue DESC;

SELECT payment_method,
       SUM(net_sales) AS revenue,
       COUNT(DISTINCT order_id) AS orders
FROM vw_sales WHERE order_status = 'Delivered'
GROUP BY payment_method ORDER BY revenue DESC;


SELECT region,
       SUM(CASE WHEN category = 'Books'          THEN net_sales ELSE 0 END) AS books,
       SUM(CASE WHEN category = 'Electronics'    THEN net_sales ELSE 0 END) AS electronics,
       SUM(CASE WHEN category = 'Fashion'        THEN net_sales ELSE 0 END) AS fashion,
       SUM(CASE WHEN category = 'Furniture'      THEN net_sales ELSE 0 END) AS furniture,
       SUM(CASE WHEN category = 'Home & Kitchen' THEN net_sales ELSE 0 END) AS home_kitchen,
       SUM(net_sales) AS total
FROM vw_sales WHERE order_status = 'Delivered'
GROUP BY region ORDER BY total DESC;

SELECT TOP 10
    RANK() OVER (ORDER BY SUM(net_sales) DESC) AS revenue_rank,
    product_name,
    category,
    SUM(quantity)  AS units,
    SUM(net_sales) AS revenue
FROM vw_sales
WHERE order_status = 'Delivered'
GROUP BY product_name, category
ORDER BY revenue DESC;      

SELECT category, product_name, revenue, rank_in_category
FROM (
    SELECT category, product_name,
           SUM(net_sales) AS revenue,
           RANK() OVER (PARTITION BY category ORDER BY SUM(net_sales) DESC) AS rank_in_category
    FROM vw_sales
    WHERE order_status = 'Delivered'
    GROUP BY category, product_name
) t
WHERE rank_in_category <= 2
ORDER BY category, rank_in_category;


SELECT TOP 10
    RANK() OVER (ORDER BY SUM(net_sales) DESC) AS spend_rank,
    customer_id, customer_name, customer_segment, city,
    COUNT(DISTINCT order_id) AS orders,
    SUM(net_sales)           AS total_spend
FROM vw_sales
WHERE order_status = 'Delivered'
GROUP BY customer_id, customer_name, customer_segment, city
ORDER BY total_spend DESC;

SELECT region, customer_name, total_spend, rnk
FROM (
    SELECT region, customer_name,
           SUM(net_sales) AS total_spend,
           RANK() OVER (PARTITION BY region ORDER BY SUM(net_sales) DESC) AS rnk
    FROM vw_sales
    WHERE order_status = 'Delivered'
    GROUP BY region, customer_name
) t
WHERE rnk <= 3
ORDER BY region, rnk;

-- Customer segment
SELECT customer_segment,
       COUNT(DISTINCT customer_id) AS customers,
       SUM(net_sales)              AS revenue,
       SUM(net_sales) / COUNT(DISTINCT customer_id) AS revenue_per_customer
FROM vw_sales
WHERE order_status = 'Delivered'
GROUP BY customer_segment ORDER BY revenue DESC;

SELECT
    SUM(CASE WHEN orders_cnt = 1 THEN 1 ELSE 0 END) AS one_time_customers,
    SUM(CASE WHEN orders_cnt > 1 THEN 1 ELSE 0 END) AS repeat_customers
FROM (
    SELECT customer_id, COUNT(DISTINCT order_id) AS orders_cnt
    FROM vw_sales WHERE order_status = 'Delivered'
    GROUP BY customer_id
) t;

SELECT TOP 20
    customer_name, order_date, order_id,
    SUM(net_sales) AS order_value,
    SUM(SUM(net_sales)) OVER (PARTITION BY customer_id ORDER BY order_date, order_id
                              ROWS UNBOUNDED PRECEDING) AS running_spend
FROM vw_sales
WHERE order_status = 'Delivered'
GROUP BY customer_id, customer_name, order_date, order_id
ORDER BY customer_name, order_date;

SELECT category,
       COUNT(DISTINCT order_id) AS total_orders,
       COUNT(DISTINCT CASE WHEN order_status = 'Cancelled' THEN order_id END) AS cancelled,
       COUNT(DISTINCT CASE WHEN order_status = 'Returned'  THEN order_id END) AS returned,
       CAST(100.0 * COUNT(DISTINCT CASE WHEN order_status <> 'Delivered' THEN order_id END)
            / COUNT(DISTINCT order_id) AS DECIMAL(5,1)) AS not_delivered_pct
FROM vw_sales
GROUP BY category ORDER BY not_delivered_pct DESC;



SELECT 'Rows in order_items' AS metric, CAST(COUNT(*) AS DECIMAL(18,2)) AS sql_value, 1690 AS expected FROM order_items
UNION ALL SELECT 'Delivered revenue',   SUM(net_sales),                       12483242.5 FROM vw_sales WHERE order_status = 'Delivered'
UNION ALL SELECT 'Delivered orders',    COUNT(DISTINCT order_id),             1042       FROM vw_sales WHERE order_status = 'Delivered'
UNION ALL SELECT 'Units sold',          SUM(quantity),                        2083       FROM vw_sales WHERE order_status = 'Delivered'
UNION ALL SELECT 'Cancelled orders',    COUNT(*),                             95         FROM orders WHERE order_status = 'Cancelled'
UNION ALL SELECT 'Returned orders',     COUNT(*),                             44         FROM orders WHERE order_status = 'Returned';
