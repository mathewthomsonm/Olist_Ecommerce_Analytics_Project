Create database sql_project_3;

use sql_project_3;

drop table customer_dataset;

Create table customer_dataset
(
customer_id varchar(50),
customer_unique_id Varchar(50),
customer_zip_code_prefix int,
customer_city Varchar(40),
customer_state varchar(10)
);

select * from customer_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customer_dataset
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

select * from customer_dataset;

create table order_items_dataset
(
order_id varchar(50),
order_item_id int,
product_id varchar(50),
seller_id varchar(50),
shipping_limit_date date,
price float,
freight_value float
);

select * from order_items_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/edited_olist_order_items_dataset.csv'
INTO TABLE order_items_dataset
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

select * from order_items_dataset;

create table order_payment_dataset
(
order_id varchar(50),
payment_sequential int,
payment_type varchar(20),
payment_installments int,
payment_value int
);

select * from order_payment_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE order_payment_dataset
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

select * from order_payment_dataset;

create table order_reviews_dataset
(
review_id varchar(50),
order_id varchar(50),
review_score int,
review_creation_date date,
review_answer_timestamp date
);

select * from order_reviews_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/edited_olist_order_reviews_dataset.csv'
INTO TABLE order_reviews_dataset
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

select * from order_reviews_dataset;

create table orders_dataset
(
order_id varchar(50),
customer_id varchar(50),
order_status varchar(25),
order_purchase_timestamp date,
order_approved_at date,
order_delivered_carrier_date date,
order_delivered_customer_date date,
order_estimated_delivery_date date
);

select * from orders_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders_dataset
FIELDS TERMINATED BY ','
Optionally enclosed by '"'
IGNORE 1 LINES
(
order_id,
customer_id,
order_status,
@order_purchase_timestamp,
@order_approved_at,
@order_delivered_carrier_date,
@order_delivered_customer_date,
@order_estimated_delivery_date)
set
order_purchase_timestamp = NULLIF(@order_purchase_timestamp,''),
order_approved_at = NULLIF(@order_approved_at,''),
order_delivered_carrier_date = NULLIF(@order_delivered_carrier_date,''),
order_delivered_customer_date = NULLIF(@order_delivered_customer_date,''),
order_estimated_delivery_date = NULLIF(@order_estimated_delivery_date,'');

select * from orders_dataset;

drop table products_dataset;

create table products_dataset
(
product_id varchar(50),
product_category_name varchar(50) null,
product_name_lenght int null,
product_description_lenght int null,
product_photos_qty int null,
product_weight_g double null,
product_length_cm double null,
product_height_cm double null,
product_width_cm double null
);

select * from products_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE products_dataset
FIELDS TERMINATED BY ','
Optionally enclosed by '"'
IGNORE 1 LINES
(
product_id,
@product_category_name,
@product_name_lenght,
@product_description_lenght,
@product_photos_qty,
@product_weight_g,
@product_length_cm,
@product_height_cm,
@product_width_cm)
set
product_category_name = NULLIF(@product_category_name,''),
product_name_lenght = NULLIF(@product_name_lenght,''),
product_description_lenght = NULLIF(@product_description_lenght,''),
product_photos_qty = NULLIF(@product_photos_qty,''),
product_weight_g = NULLIF(@product_weight_g,''),
product_length_cm = NULLIF(@product_length_cm,''),
product_height_cm = NULLIF(@product_height_cm,''),
product_width_cm = NULLIF(@product_width_cm,'')
;

select COUNT(*) from products_dataset;

drop table sellers_dataset;

create table sellers_dataset
(
seller_id varchar(50),
seller_zip_code_prefix int,
seller_city varchar(30),
seller_state varchar(5)
);

select * from sellers_dataset;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_sellers_dataset.csv'
INTO TABLE sellers_dataset
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

select count(*) from sellers_dataset;

create table product_category_translation
(
product_category_name varchar(50),
product_category_name_english varchar(50)
);

select * from product_category_translation;

set global local_infile = 1;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE product_category_translation
FIELDS TERMINATED BY ','
IGNORE 1 LINES;

select * from product_category_translation;

-- Total Revenue
SELECT ROUND(SUM(payment_value),2) AS Total_Revenue
FROM order_payment_dataset;

-- Total Orders
SELECT COUNT(DISTINCT order_id) AS Total_Orders
FROM orders_dataset;

-- Average Order Value
SELECT
ROUND(
SUM(payment_value) /
COUNT(DISTINCT order_id),2
) AS Avg_Order_Value
FROM order_payment_dataset;


-- Total Customers
SELECT COUNT(DISTINCT customer_id) AS Total_Customers
FROM customer_dataset;

-- Average Review score
SELECT ROUND(AVG(review_score),2) AS Avg_Review_Score
FROM order_reviews_dataset;

-- Total Products sold
SELECT COUNT(*) AS Products_Sold
FROM order_items_dataset;

-- Monthly Revenue Trend
SELECT
DATE_FORMAT(o.order_purchase_timestamp,'%Y-%m') AS Month,
ROUND(SUM(p.payment_value),2) AS Revenue
FROM orders_dataset o
JOIN order_payment_dataset p
ON o.order_id = p.order_id
GROUP BY Month
ORDER BY Month;

-- Top 10 Product Categories
SELECT
pct.product_category_name_english,
COUNT(*) AS Products_Sold
FROM order_items_dataset oi
JOIN products_dataset pd
ON oi.product_id = pd.product_id
JOIN product_category_translation pct
ON pd.product_category_name =
pct.product_category_name
GROUP BY pct.product_category_name_english
ORDER BY Products_Sold DESC
LIMIT 10;

-- Revenue By Payment Type
SELECT
payment_type,
ROUND(SUM(payment_value),2) AS Revenue
FROM order_payment_dataset
GROUP BY payment_type;

-- Orders by Order Status
SELECT
order_status,
COUNT(*) AS Orders_Count
FROM orders_dataset
GROUP BY order_status;

-- Top 10 States by Revenue
SELECT
c.customer_state,
ROUND(SUM(p.payment_value),2) AS Revenue
FROM customer_dataset c
JOIN orders_dataset o
ON c.customer_id = o.customer_id
JOIN order_payment_dataset p
ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY Revenue DESC
LIMIT 10;

-- Review Score Distribution
SELECT
review_score,
COUNT(*) AS Reviews
FROM order_reviews_dataset
GROUP BY review_score
ORDER BY review_score;