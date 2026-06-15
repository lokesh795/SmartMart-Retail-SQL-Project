# LEt me set the default DB 
use smartmart_retail_sql_project;

################# 1. Customer Analysis ################
# 1. Management wants to know the total number of customers available for sales and marketing campaigns.
SELECT COUNT(*) AS total_customers
FROM customers;
# 2.Management wants to understand which cities have the strongest customer presence. 
SELECT 
    city,
    COUNT(customer_id) AS total_customers
FROM customers
GROUP BY city
ORDER BY total_customers DESC;
# 3. The company wants to identify customers who contribute the highest revenue. 
SELECT 
    c.customer_id,
    c.customer_name,
    c.city,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
JOIN order_items oi 
    ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_revenue DESC
LIMIT 10;
# 4.Management wants to know how many customers are purchasing more than once. 
SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY total_orders DESC;

# 5. The company wants to identify registered customers who have not placed any orders. 
SELECT 
    c.customer_id,
    c.customer_name,
    c.city
FROM customers c
LEFT JOIN orders o 
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

# 6. Management wants to segment customers based on total spending.
WITH customer_revenue AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_spent
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT 
    customer_id,
    customer_name,
    ROUND(total_spent, 2) AS total_spent,
    CASE
        WHEN total_spent >= 100000 THEN 'VIP Customer'
        WHEN total_spent >= 50000 THEN 'High Value Customer'
        WHEN total_spent >= 20000 THEN 'Regular Customer'
        ELSE 'Low Value Customer'
    END AS customer_segment
FROM customer_revenue
ORDER BY total_spent DESC;

############################### 2. Product Analysis #############################
# 1. Management wants to identify products that generate the highest revenue.
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC
LIMIT 10;

# 2. The company wants to know which products are most frequently purchased.
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS total_quantity_sold
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_quantity_sold DESC
LIMIT 10;

select * from products;
# 3. Management wants to identify products that are listed but never sold.
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price
FROM products p
LEFT JOIN order_items oi 
    ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

# 4. Management wants to know which product categories perform best.
SELECT 
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

# 5. Management wants to identify products generating very low revenue.
SELECT 
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING revenue < 5000
ORDER BY revenue ASC;
# I want the number of lowe performing products
select count(*) from 
(SELECT 
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING revenue < 5000
ORDER BY revenue ASC) as tb;

# alternative:
with low_products as
(SELECT 
    p.product_id,
    p.product_name,
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM products p
JOIN order_items oi 
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
HAVING revenue < 5000
ORDER BY revenue ASC)
select count(*) from low_products;

# 6. Management wants to rank products within each category.
SELECT 
    product_id,
    product_name,
    category,
    total_revenue,
    DENSE_RANK() OVER (
        PARTITION BY category 
        ORDER BY total_revenue DESC
    ) AS product_rank
FROM (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
    FROM products p
    JOIN order_items oi 
        ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name, p.category
) AS product_sales;

######################### 3. Sales Analysis ##############################
# 1. Management wants to know total business revenue.
SELECT 
    ROUND(SUM(quantity * unit_price), 2) AS total_revenue
FROM order_items;

# 2. Management wants to understand monthly revenue movement.
SELECT 
    YEAR(o.order_date) AS sales_year,
    MONTH(o.order_date) AS sales_month,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY sales_year, sales_month;
# 3. Management wants to compare revenue across quarters.
SELECT 
    YEAR(o.order_date) AS sales_year,
    QUARTER(o.order_date) AS sales_quarter,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS quarterly_revenue
FROM orders o
JOIN order_items oi 
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_date), QUARTER(o.order_date)
ORDER BY sales_year, sales_quarter;
# 4. Management wants to know the average revenue generated per order.
WITH order_revenue AS (
    SELECT 
        order_id,
        SUM(quantity * unit_price) AS order_value
    FROM order_items
    GROUP BY order_id
)
SELECT 
    ROUND(AVG(order_value), 2) AS average_order_value
FROM order_revenue;

# 5. Management wants to identify premium transactions.
WITH order_revenue AS (
    SELECT 
        order_id,
        SUM(quantity * unit_price) AS order_value
    FROM order_items
    GROUP BY order_id
)
SELECT 
    order_id,
    ROUND(order_value, 2) AS order_value
FROM order_revenue
WHERE order_value > (
    SELECT AVG(order_value)
    FROM order_revenue
)
ORDER BY order_value DESC;

############################# 4. Employees Analysis ######################
# 1. Employees wise reveneu
SELECT 
    e.employee_id,
    e.employee_name,
    e.department,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue_generated
FROM employees e
JOIN orders o 
    ON e.employee_id = o.employee_id
JOIN order_items oi 
    ON o.order_id = oi.order_id
GROUP BY e.employee_id, e.employee_name, e.department
ORDER BY revenue_generated DESC;

# 2. Management wants to identify best performers.
with temp_table as
(SELECT 
    employee_id,
    employee_name,
    revenue_generated,
    DENSE_RANK() OVER (ORDER BY revenue_generated DESC) AS employee_rank
FROM (
    SELECT 
        e.employee_id,
        e.employee_name,
        SUM(oi.quantity * oi.unit_price) AS revenue_generated
    FROM employees e
    JOIN orders o 
        ON e.employee_id = o.employee_id
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY e.employee_id, e.employee_name
) AS emp_sales
)
select * from temp_table where employee_rank <= 10;

# 3. Management wants to identify employees not linked to any orders.
SELECT 
    e.employee_id,
    e.employee_name,
    e.department
FROM employees e
LEFT JOIN orders o 
    ON e.employee_id = o.employee_id
WHERE o.order_id IS NULL;

############################## Advanced Analysis ########################
# Management wants to know whether a small percentage of customers generate most revenue.
WITH customer_revenue AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.customer_name
),
ranked_customers AS (
    SELECT 
        customer_id,
        customer_name,
        revenue,
        NTILE(5) OVER (ORDER BY revenue DESC) AS customer_group
    FROM customer_revenue
)
SELECT 
    customer_group,
    COUNT(*) AS total_customers,
    ROUND(SUM(revenue), 2) AS group_revenue
FROM ranked_customers
GROUP BY customer_group
ORDER BY customer_group;

# 2. Management wants to understand cumulative revenue growth.
WITH monthly_sales AS (
    SELECT 
        YEAR(o.order_date) AS sales_year,
        MONTH(o.order_date) AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY YEAR(o.order_date), MONTH(o.order_date)
)
SELECT 
    sales_year,
    sales_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY sales_year, sales_month
        ), 2
    ) AS running_revenue
FROM monthly_sales;
# 3. Management wants to know whether revenue is increasing or decreasing month by month.
WITH monthly_sales AS (
    SELECT 
        YEAR(o.order_date) AS sales_year,
        MONTH(o.order_date) AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY YEAR(o.order_date), MONTH(o.order_date)
)
SELECT 
    sales_year,
    sales_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(
        LAG(monthly_revenue) OVER (
            ORDER BY sales_year, sales_month
        ), 2
    ) AS previous_month_revenue,
    ROUND(
        monthly_revenue - LAG(monthly_revenue) OVER (
            ORDER BY sales_year, sales_month
        ), 2
    ) AS revenue_difference
FROM monthly_sales;





































 