CREATE DATABASE customer_analysis;
USE customer_analysis;

select * from customers;
select * from orderitems;
select * from orders;
select * from products;


-- CHECKING THE TOTAL COUNTS OF ROWS IN EACH TABLES
SELECT COUNT(*) AS total_customers
FROM customers;

SELECT COUNT(*) AS total_products
FROM products;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT COUNT(*) AS total_order_items
FROM orderitems;

-- ALTER THE IDS NAME DUE TO IMPORTING IN UTF 8 BOM
ALTER TABLE customers
CHANGE COLUMN `ï»¿customer_id` customer_id INT NOT NULL;

ALTER TABLE products
CHANGE COLUMN `ï»¿product_id` product_id INT NOT NULL;

ALTER TABLE orders
CHANGE COLUMN `ï»¿order_id` order_id INT NOT NULL;

ALTER TABLE orderitems
CHANGE COLUMN `ï»¿order_item_id` order_item_id INT NOT NULL;

-- CHECKING FOR THE NULL VALUES

-- CUSTOMERS
SELECT
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(customer_name IS NULL) AS null_name,
    SUM(age IS NULL) AS null_age,
    SUM(city IS NULL) AS null_city,
    SUM(signup_date IS NULL) AS null_signup_date
FROM customers;

-- PRODUCTS
SELECT
    SUM(product_id IS NULL) AS null_product_id,
    SUM(product_name IS NULL) AS null_product_name,
    SUM(category IS NULL) AS null_category,
    SUM(unit_price IS NULL) AS null_price
FROM products;

-- ORDERS
SELECT
    SUM(order_id IS NULL) AS null_order_id,
    SUM(customer_id IS NULL) AS null_customer_id,
    SUM(order_date IS NULL) AS null_order_date,
    SUM(total_amount IS NULL) AS null_amount,
    SUM(order_status IS NULL) AS null_status
FROM orders;

-- ORDERITEMS
SELECT
    SUM(order_item_id IS NULL) AS null_item_id,
    SUM(order_id IS NULL) AS null_order_id,
    SUM(product_id IS NULL) AS null_product_id,
    SUM(quantity IS NULL) AS null_quantity
FROM orderitems;


-- CHECKING DUPLICATE RECORDS

SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


SELECT product_id, COUNT(*)
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;


SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


SELECT order_item_id, COUNT(*)
FROM orderitems
GROUP BY order_item_id
HAVING COUNT(*) > 1;

-- CHECK INCORRECT DATA LIKE INCORRECT AGE,UNIT PRICE

SELECT *
FROM customers
WHERE age < 18 OR age > 100;

SELECT *
FROM products
WHERE unit_price <= 0;

SHOW KEYS FROM customers
WHERE Key_name = 'PRIMARY';

-- CHECKING FOREIGN KEY AND PRIMARY KEY

ALTER TABLE customers
ADD PRIMARY KEY (customer_id);

ALTER TABLE orders
ADD PRIMARY KEY (order_id);

ALTER TABLE products
ADD PRIMARY KEY (product_id);

ALTER TABLE orderitems
ADD PRIMARY KEY (order_item_id);

SHOW KEYS FROM customers;
SHOW KEYS FROM products;
SHOW KEYS FROM orders;
SHOW KEYS FROM orderitems;

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE orderitems
ADD CONSTRAINT fk_orderitems_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE orderitems
ADD CONSTRAINT fk_orderitems_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);


-- ANALYSIS
SELECT order_status, COUNT(*) FROM orders GROUP BY order_status;
SELECT MIN(order_date), MAX(order_date), COUNT(*) FROM orders;

-- NEW TABLE ANALYSIS
DROP TABLE IF EXISTS Analysis;

CREATE TABLE Analysis (
    customer_id          INT PRIMARY KEY,
    customer_name        VARCHAR(100),
    city                 VARCHAR(100),
    signup_date          DATE,
    recency_days         INT,
    frequency_orders     INT,
    monetary_value       DECIMAL(12,2),
    average_order_value  DECIMAL(12,2),
    tenure_days          INT,
    estimated_12m_clv    DECIMAL(12,2),
    r_score              TINYINT,
    f_score              TINYINT,
    m_score              TINYINT,
    rfm_score            VARCHAR(3),
    customer_segment     VARCHAR(30),
    state                VARCHAR(100),
    gender               VARCHAR(20),
    age                  INT,
    acquisition_channel  VARCHAR(50)
);

TRUNCATE TABLE Analysis;

CREATE OR REPLACE VIEW valid_orders AS
SELECT * FROM orders WHERE order_status NOT IN ('Cancelled', 'Returned');
SELECT * FROM valid_orders;


INSERT INTO Analysis (customer_id, customer_name, city, signup_date, state, gender, age, acquisition_channel)
SELECT customer_id, customer_name, city, signup_date, state, gender, age, acquisition_channel
FROM customers
WHERE customer_id IN (SELECT customer_id FROM valid_orders);

SELECT COUNT(*) FROM Analysis;

-- Q1) FREQUENCY ORDERS
-- Number of valid orders per customer.

UPDATE Analysis a
JOIN (SELECT customer_id, COUNT(order_id) AS cnt
      FROM valid_orders GROUP BY customer_id) x
  ON x.customer_id = a.customer_id
SET a.frequency_orders = x.cnt;
SELECT * FROM Analysis;

-- Q2) MONETORY VALUE
-- Total spend per customer.

UPDATE Analysis a
JOIN (SELECT customer_id, SUM(total_amount) AS total
      FROM valid_orders GROUP BY customer_id) x
  ON x.customer_id = a.customer_id
SET a.monetary_value = ROUND(x.total, 2);
select *  from Analysis;

-- Q3) AVERAGE ORDER VALUE
-- Total spend divided by number of orders

UPDATE Analysis
SET average_order_value = ROUND(monetary_value / frequency_orders, 2)
WHERE customer_id > 0;
SELECT * FROM ANALYSIS;

-- Q4)RECENCY DAY
-- Days between the customer’s last order and the latest order date in the data.

UPDATE Analysis a
JOIN (SELECT customer_id, MAX(order_date) AS last_order
      FROM valid_orders GROUP BY customer_id) x
  ON x.customer_id = a.customer_id
SET a.recency_days = DATEDIFF((SELECT MAX(order_date) FROM valid_orders), x.last_order);

SELECT * FROM ANALYSIS;

-- Q5) TENURE DAY
-- Days from signup to the latest order date in the data.

UPDATE Analysis
SET tenure_days = DATEDIFF((SELECT MAX(order_date) FROM valid_orders), signup_date)
WHERE customer_id > 0;
SELECT * FROM ANALYSIS;

-- Q6) ESTIMATED 12MONTH CLV
-- Average order value × orders per day × 365. Tenure is floored at 30 days so new customers don’t get inflated values.

UPDATE Analysis
SET estimated_12m_clv = ROUND(average_order_value * (frequency_orders / GREATEST(tenure_days, 30)) * 365, 2)
WHERE customer_id > 0;
SELECT * FROM ANALYSIS;

-- Q)7: R_SCORE
-- 1 to 5, where 5 means the most recent buyers.

UPDATE Analysis a
JOIN (SELECT customer_id, NTILE(5) OVER (ORDER BY recency_days DESC) AS s
      FROM Analysis) t
  ON t.customer_id = a.customer_id
SET a.r_score = t.s;
SELECT * FROM ANALYSIS;

-- Q8)F_SCORE
-- 5 means the most frequent buyers.

UPDATE Analysis a
JOIN (SELECT customer_id, NTILE(5) OVER (ORDER BY frequency_orders) AS s
      FROM Analysis) t
  ON t.customer_id = a.customer_id
SET a.f_score = t.s;

SELECT * FROM ANALYSIS;

-- Q9)M_SCORE
-- 5 means the highest spenders.

UPDATE Analysis a
JOIN (SELECT customer_id, NTILE(5) OVER (ORDER BY monetary_value) AS s
      FROM Analysis) t
  ON t.customer_id = a.customer_id
SET a.m_score = t.s;
SELECT * FROM ANALYSIS;


-- Q10)RFM_SCORE
-- The three scores joined

UPDATE Analysis
SET rfm_score = CONCAT(r_score, f_score, m_score)
WHERE customer_id > 0;
SELECT * FROM ANALYSIS;

-- Q11)CUSTOMER SEGMENTATION
-- The order of the rules matters, because the first matching rule wins.


UPDATE Analysis
SET customer_segment = CASE
    WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
    WHEN r_score <= 2 AND f_score >= 4                  THEN 'Cannot Lose Them'
    WHEN r_score >= 3 AND f_score >= 3                  THEN 'Loyal Customers'
    WHEN r_score >= 4 AND f_score <= 2                  THEN 'New / Promising'
    WHEN r_score <= 2 AND f_score >= 3                  THEN 'At Risk'
    WHEN r_score <= 2 AND f_score <= 2                  THEN 'Lost / Hibernating'
    ELSE 'Needs Attention'
END
WHERE customer_id > 0;
SELECT * FROM ANALYSIS;

