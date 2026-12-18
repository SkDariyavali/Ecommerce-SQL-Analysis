-- E-COMMERCE SQL ANALYSIS | Brazilian Olist dataset | MySQL 8.0
-- Setup: use a NEW database named ecommerce_analysis_portfolio.
-- Do not run setup against an existing project database.
-- Place all nine original CSV files in the server's secure_file_priv directory.
-- Replace the example Windows import paths if your server uses another directory.
-- Run setup once, in sections; inspect import warnings before continuing.
-- Revenue means delivered merchandise value, excluding freight (not platform profit).
-- Delivery timeliness uses timestamps, including the estimated midnight cutoff.
-- Geolocation uses an approximate bounding box, not an exact national boundary.
-- Original geolocation import warning was not resolved; verify against source CSV.

CREATE DATABASE ecommerce_analysis_portfolio CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE ecommerce_analysis_portfolio;
SHOW VARIABLES LIKE 'secure_file_priv';

-- 01 | Schema and CSV imports
CREATE TABLE orders (
    order_id VARCHAR(32),
    customer_id VARCHAR(32),
    order_status VARCHAR(20),
    order_purchase_timestamp VARCHAR(32),
    order_approved_at VARCHAR(32),
    order_delivered_carrier_date VARCHAR(32),
    order_delivered_customer_date VARCHAR(32),
    order_estimated_delivery_date VARCHAR(32)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, order_purchase_timestamp,
 order_approved_at, order_delivered_carrier_date,
 order_delivered_customer_date, @estimated_date)
SET order_estimated_delivery_date = TRIM(TRAILING '\r' FROM @estimated_date);

CREATE TABLE customers (
    customer_id VARCHAR(32),
    customer_unique_id VARCHAR(32),
    customer_zip_code_prefix VARCHAR(5),
    customer_city VARCHAR(100),
    customer_state VARCHAR(2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

CREATE TABLE order_items (
    order_id VARCHAR(32),
    order_item_id INT,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_order_items
FROM order_items;

CREATE TABLE order_payments (
    order_id VARCHAR(32),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) AS total_payments
FROM order_payments;

CREATE TABLE products (
    product_id VARCHAR(32),
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g DECIMAL(10,2),
    product_length_cm DECIMAL(10,2),
    product_height_cm DECIMAL(10,2),
    product_width_cm DECIMAL(10,2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    @category,
    @name_length,
    @description_length,
    @photos,
    @weight,
    @length,
    @height,
    @width
)
SET
    product_category_name = NULLIF(@category, ''),
    product_name_lenght = NULLIF(@name_length, ''),
    product_description_lenght = NULLIF(@description_length, ''),
    product_photos_qty = NULLIF(@photos, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(TRIM(TRAILING '\r' FROM @width), '');

SELECT COUNT(*) AS total_products
FROM products;

CREATE TABLE sellers (
    seller_id VARCHAR(32),
    seller_zip_code_prefix VARCHAR(5),
    seller_city VARCHAR(100),
    seller_state VARCHAR(2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    @state
)
SET seller_state = TRIM(TRAILING '\r' FROM @state);

SELECT COUNT(*) AS total_sellers
FROM sellers;

CREATE TABLE order_reviews (
    review_id VARCHAR(32),
    order_id VARCHAR(32),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    @comment_title,
    @comment_message,
    review_creation_date,
    @answer_timestamp
)
SET
    review_comment_title = NULLIF(@comment_title, ''),
    review_comment_message = NULLIF(@comment_message, ''),
    review_answer_timestamp = NULLIF(
        TRIM(TRAILING '\r' FROM @answer_timestamp), ''
    );

SELECT COUNT(*) AS total_reviews
FROM order_reviews;

CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(5),
    geolocation_lat DECIMAL(12,8),
    geolocation_lng DECIMAL(12,8),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    @state
)
SET geolocation_state = TRIM(TRAILING '\r' FROM @state);

SHOW WARNINGS;

SELECT COUNT(*) AS total_geolocation
FROM geolocation;

SELECT
    COUNT(*) AS total_records,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude,
    SUM(geolocation_lat NOT BETWEEN -90 AND 90) AS invalid_latitude,
    SUM(geolocation_lng NOT BETWEEN -180 AND 180) AS invalid_longitude,
    SUM(geolocation_state IS NULL OR
        CHAR_LENGTH(geolocation_state) <> 2) AS invalid_state
FROM geolocation;

CREATE TABLE product_category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE product_category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_category_name,
    @english_name
)
SET product_category_name_english =
    TRIM(TRAILING '\r' FROM @english_name);

SELECT COUNT(*) AS total_categories
FROM product_category_translation;

-- 02 | Data quality audit

-- Verify row counts of all tables

SELECT 'orders' AS table_name, COUNT(*) AS total_records
FROM orders
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'product_category_translation', COUNT(*)
FROM product_category_translation;

-- Missing values analysis in orders table

SELECT
    COUNT(*) AS total_orders,
    SUM(NULLIF(TRIM(order_id), '') IS NULL)
        AS missing_order_id,
    SUM(NULLIF(TRIM(customer_id), '') IS NULL)
        AS missing_customer_id,
    SUM(NULLIF(TRIM(order_status), '') IS NULL)
        AS missing_order_status,
    SUM(NULLIF(TRIM(order_purchase_timestamp), '') IS NULL)
        AS missing_purchase_date,
    SUM(NULLIF(TRIM(order_approved_at), '') IS NULL)
        AS missing_approval_date,
    SUM(NULLIF(TRIM(order_delivered_carrier_date), '') IS NULL)
        AS missing_carrier_date,
    SUM(NULLIF(TRIM(order_delivered_customer_date), '') IS NULL)
        AS missing_delivery_date,
    SUM(NULLIF(TRIM(order_estimated_delivery_date), '') IS NULL)
        AS missing_estimated_date
FROM orders;

-- Duplicate orders analysis

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_orders
FROM orders;

-- Missing values analysis in customers table

SELECT
    COUNT(*) AS total_customers,
    SUM(NULLIF(TRIM(customer_id), '') IS NULL)
        AS missing_customer_id,
    SUM(NULLIF(TRIM(customer_unique_id), '') IS NULL)
        AS missing_unique_id,
    SUM(NULLIF(TRIM(customer_zip_code_prefix), '') IS NULL)
        AS missing_zip_code,
    SUM(NULLIF(TRIM(customer_city), '') IS NULL)
        AS missing_city,
    SUM(NULLIF(TRIM(customer_state), '') IS NULL)
        AS missing_state
FROM customers;

-- Duplicate customers analysis

SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_id) AS distinct_customer_ids,
    COUNT(*) - COUNT(DISTINCT customer_id)
        AS duplicate_customer_ids,
    COUNT(DISTINCT customer_unique_id)
        AS unique_customers
FROM customers;

-- Missing values analysis in order_items table

SELECT
    COUNT(*) AS total_order_items,
    SUM(NULLIF(TRIM(order_id), '') IS NULL)
        AS missing_order_id,
    SUM(order_item_id IS NULL)
        AS missing_order_item_id,
    SUM(NULLIF(TRIM(product_id), '') IS NULL)
        AS missing_product_id,
    SUM(NULLIF(TRIM(seller_id), '') IS NULL)
        AS missing_seller_id,
    SUM(shipping_limit_date IS NULL)
        AS missing_shipping_date,
    SUM(price IS NULL)
        AS missing_price,
    SUM(freight_value IS NULL)
        AS missing_freight_value
FROM order_items;

-- Duplicate order items analysis

SELECT
    COUNT(*) AS total_order_items,
    COUNT(DISTINCT order_id, order_item_id)
        AS unique_order_items,
    COUNT(*) - COUNT(DISTINCT order_id, order_item_id)
        AS duplicate_order_items
FROM order_items;

-- Price and freight value validation

SELECT
    COUNT(*) AS total_order_items,
    SUM(price < 0) AS negative_price,
    SUM(price = 0) AS zero_price,
    SUM(freight_value < 0) AS negative_freight,
    SUM(freight_value = 0) AS zero_freight,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight
FROM order_items;

-- Missing values analysis in order_payments table

SELECT
    COUNT(*) AS total_payments,
    SUM(NULLIF(TRIM(order_id), '') IS NULL)
        AS missing_order_id,
    SUM(payment_sequential IS NULL)
        AS missing_payment_sequential,
    SUM(NULLIF(TRIM(payment_type), '') IS NULL)
        AS missing_payment_type,
    SUM(payment_installments IS NULL)
        AS missing_installments,
    SUM(payment_value IS NULL)
        AS missing_payment_value
FROM order_payments;

-- Duplicate payments analysis

SELECT
    COUNT(*) AS total_payments,
    COUNT(DISTINCT order_id, payment_sequential)
        AS unique_payments,
    COUNT(*) - COUNT(DISTINCT order_id, payment_sequential)
        AS duplicate_payments
FROM order_payments;

-- Payment value and installments validation

SELECT
    COUNT(*) AS total_payments,
    SUM(payment_value < 0) AS negative_payment,
    SUM(payment_value = 0) AS zero_payment,
    SUM(payment_installments < 0) AS negative_installments,
    SUM(payment_installments = 0) AS zero_installments,
    MIN(payment_value) AS minimum_payment,
    MAX(payment_value) AS maximum_payment,
    MIN(payment_installments) AS minimum_installments,
    MAX(payment_installments) AS maximum_installments
FROM order_payments;

-- Missing values analysis in products table

SELECT
    COUNT(*) AS total_products,
    SUM(NULLIF(TRIM(product_id), '') IS NULL)
        AS missing_product_id,
    SUM(NULLIF(TRIM(product_category_name), '') IS NULL)
        AS missing_category,
    SUM(product_name_lenght IS NULL)
        AS missing_name_length,
    SUM(product_description_lenght IS NULL)
        AS missing_description_length,
    SUM(product_photos_qty IS NULL)
        AS missing_photos,
    SUM(product_weight_g IS NULL)
        AS missing_weight,
    SUM(product_length_cm IS NULL)
        AS missing_length,
    SUM(product_height_cm IS NULL)
        AS missing_height,
    SUM(product_width_cm IS NULL)
        AS missing_width
FROM products;

-- Duplicate products analysis

SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_products,
    COUNT(*) - COUNT(DISTINCT product_id)
        AS duplicate_products
FROM products;

-- Product weight and dimensions validation

SELECT
    COUNT(*) AS total_products,
    SUM(product_weight_g < 0) AS negative_weight,
    SUM(product_weight_g = 0) AS zero_weight,
    SUM(product_length_cm <= 0) AS invalid_length,
    SUM(product_height_cm <= 0) AS invalid_height,
    SUM(product_width_cm <= 0) AS invalid_width,
    MIN(product_weight_g) AS minimum_weight,
    MAX(product_weight_g) AS maximum_weight,
    MIN(product_length_cm) AS minimum_length,
    MAX(product_length_cm) AS maximum_length,
    MIN(product_height_cm) AS minimum_height,
    MAX(product_height_cm) AS maximum_height,
    MIN(product_width_cm) AS minimum_width,
    MAX(product_width_cm) AS maximum_width
FROM products;

-- Missing values analysis in sellers table

SELECT
    COUNT(*) AS total_sellers,
    SUM(NULLIF(TRIM(seller_id), '') IS NULL)
        AS missing_seller_id,
    SUM(NULLIF(TRIM(seller_zip_code_prefix), '') IS NULL)
        AS missing_zip_code,
    SUM(NULLIF(TRIM(seller_city), '') IS NULL)
        AS missing_city,
    SUM(NULLIF(TRIM(seller_state), '') IS NULL)
        AS missing_state
FROM sellers;

-- Duplicate sellers analysis

SELECT
    COUNT(*) AS total_sellers,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    COUNT(*) - COUNT(DISTINCT seller_id)
        AS duplicate_sellers
FROM sellers;

-- Seller zip code and state validation

SELECT
    COUNT(*) AS total_sellers,
    SUM(seller_zip_code_prefix NOT REGEXP '^[0-9]{5}$')
        AS invalid_zip_code,
    SUM(seller_state NOT IN (
        'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF',
        'ES', 'GO', 'MA', 'MT', 'MS', 'MG', 'PA',
        'PB', 'PR', 'PE', 'PI', 'RJ', 'RN', 'RS',
        'RO', 'RR', 'SC', 'SP', 'SE', 'TO'
    )) AS invalid_state,
    COUNT(DISTINCT seller_city) AS unique_cities,
    COUNT(DISTINCT seller_state) AS unique_states
FROM sellers;

-- Missing values analysis in order_reviews table

SELECT
    COUNT(*) AS total_reviews,
    SUM(NULLIF(TRIM(review_id), '') IS NULL)
        AS missing_review_id,
    SUM(NULLIF(TRIM(order_id), '') IS NULL)
        AS missing_order_id,
    SUM(review_score IS NULL)
        AS missing_review_score,
    SUM(NULLIF(TRIM(review_comment_title), '') IS NULL)
        AS missing_comment_title,
    SUM(NULLIF(TRIM(review_comment_message), '') IS NULL)
        AS missing_comment_message,
    SUM(review_creation_date IS NULL)
        AS missing_creation_date,
    SUM(review_answer_timestamp IS NULL)
        AS missing_answer_timestamp
FROM order_reviews;

-- Duplicate reviews analysis

SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_id) AS unique_review_ids,
    COUNT(*) - COUNT(DISTINCT review_id)
        AS repeated_review_ids,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(DISTINCT review_id, order_id)
        AS unique_review_order_pairs,
    COUNT(*) - COUNT(DISTINCT review_id, order_id)
        AS repeated_review_order_pairs
FROM order_reviews;

-- Review score validation

SELECT
    COUNT(*) AS total_reviews,
    SUM(review_score < 1 OR review_score > 5)
        AS invalid_review_scores,
    MIN(review_score) AS minimum_score,
    MAX(review_score) AS maximum_score,
    ROUND(AVG(review_score), 2) AS average_score,
    SUM(review_score = 1) AS one_star_reviews,
    SUM(review_score = 2) AS two_star_reviews,
    SUM(review_score = 3) AS three_star_reviews,
    SUM(review_score = 4) AS four_star_reviews,
    SUM(review_score = 5) AS five_star_reviews
FROM order_reviews;

-- Review date validation

SELECT
    COUNT(*) AS total_reviews,
    SUM(review_answer_timestamp < review_creation_date)
        AS invalid_review_dates,
    MIN(review_creation_date) AS earliest_review_date,
    MAX(review_creation_date) AS latest_review_date,
    MIN(review_answer_timestamp) AS earliest_answer_date,
    MAX(review_answer_timestamp) AS latest_answer_date
FROM order_reviews;

-- Missing values analysis in geolocation table

SELECT
    COUNT(*) AS total_geolocation_records,
    SUM(NULLIF(TRIM(geolocation_zip_code_prefix), '') IS NULL)
        AS missing_zip_code,
    SUM(geolocation_lat IS NULL)
        AS missing_latitude,
    SUM(geolocation_lng IS NULL)
        AS missing_longitude,
    SUM(NULLIF(TRIM(geolocation_city), '') IS NULL)
        AS missing_city,
    SUM(NULLIF(TRIM(geolocation_state), '') IS NULL)
        AS missing_state
FROM geolocation;

-- Duplicate geolocation records analysis

SELECT
    COUNT(*) AS total_geolocation_records,
    COUNT(DISTINCT geolocation_zip_code_prefix)
        AS unique_zip_codes,
    COUNT(DISTINCT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    ) AS unique_records,
    COUNT(*) - COUNT(DISTINCT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    ) AS duplicate_records
FROM geolocation;

-- Geolocation coordinates validation

SELECT
    COUNT(*) AS total_geolocation_records,
    SUM(geolocation_lat < -90 OR geolocation_lat > 90)
        AS invalid_latitude,
    SUM(geolocation_lng < -180 OR geolocation_lng > 180)
        AS invalid_longitude,
    SUM(geolocation_lat = 0) AS zero_latitude,
    SUM(geolocation_lng = 0) AS zero_longitude,
    MIN(geolocation_lat) AS minimum_latitude,
    MAX(geolocation_lat) AS maximum_latitude,
    MIN(geolocation_lng) AS minimum_longitude,
    MAX(geolocation_lng) AS maximum_longitude
FROM geolocation;

-- Geolocation zip code and state validation

SELECT
    COUNT(*) AS total_geolocation_records,
    SUM(geolocation_zip_code_prefix NOT REGEXP '^[0-9]{5}$')
        AS invalid_zip_code,
    SUM(geolocation_state NOT IN (
        'AC', 'AL', 'AP', 'AM', 'BA', 'CE', 'DF',
        'ES', 'GO', 'MA', 'MT', 'MS', 'MG', 'PA',
        'PB', 'PR', 'PE', 'PI', 'RJ', 'RN', 'RS',
        'RO', 'RR', 'SC', 'SP', 'SE', 'TO'
    )) AS invalid_state,
    COUNT(DISTINCT geolocation_city) AS unique_cities,
    COUNT(DISTINCT geolocation_state) AS unique_states
FROM geolocation;

-- Brazil geographic boundary validation

SELECT
    COUNT(*) AS total_geolocation_records,
    SUM(geolocation_lat NOT BETWEEN -34 AND 6)
        AS outside_latitude,
    SUM(geolocation_lng NOT BETWEEN -74 AND -28)
        AS outside_longitude,
    SUM(
        geolocation_lat NOT BETWEEN -34 AND 6
        OR geolocation_lng NOT BETWEEN -74 AND -28
    ) AS outside_brazil_range,
    SUM(
        geolocation_lat BETWEEN -34 AND 6
        AND geolocation_lng BETWEEN -74 AND -28
    ) AS within_brazil_range
FROM geolocation;

-- Missing values analysis in product_category_translation table

SELECT
    COUNT(*) AS total_categories,
    SUM(NULLIF(TRIM(product_category_name), '') IS NULL)
        AS missing_category_name,
    SUM(NULLIF(TRIM(product_category_name_english), '') IS NULL)
        AS missing_english_category_name
FROM product_category_translation;

-- Duplicate category translation analysis

SELECT
    COUNT(*) AS total_categories,
    COUNT(DISTINCT product_category_name)
        AS unique_categories,
    COUNT(DISTINCT product_category_name_english)
        AS unique_english_categories,
    COUNT(*) - COUNT(DISTINCT product_category_name)
        AS duplicate_categories,
    COUNT(*) - COUNT(DISTINCT product_category_name_english)
        AS duplicate_english_categories
FROM product_category_translation;

-- Inspect missing date formats before cleaning

SELECT
    COUNT(*) AS total_orders,
    SUM(order_approved_at IS NULL)
        AS null_approval_dates,
    SUM(TRIM(order_approved_at) = '')
        AS blank_approval_dates,
    SUM(order_delivered_carrier_date IS NULL)
        AS null_carrier_dates,
    SUM(TRIM(order_delivered_carrier_date) = '')
        AS blank_carrier_dates,
    SUM(order_delivered_customer_date IS NULL)
        AS null_delivery_dates,
    SUM(TRIM(order_delivered_customer_date) = '')
        AS blank_delivery_dates
FROM orders;

-- 03 | Data cleaning and validation

-- Create backup table before data cleaning

CREATE TABLE orders_backup LIKE orders;

INSERT INTO orders_backup
SELECT * FROM orders;

-- Verify corrected backup

SELECT
    (SELECT COUNT(*) FROM orders) AS original_records,
    (SELECT COUNT(*) FROM orders_backup) AS backup_records,
    (SELECT COUNT(DISTINCT order_id) FROM orders_backup)
        AS unique_backup_records;

-- Convert blank date values to NULL

SET @previous_safe_updates = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

UPDATE orders
SET
    order_approved_at =
        NULLIF(TRIM(order_approved_at), ''),
    order_delivered_carrier_date =
        NULLIF(TRIM(order_delivered_carrier_date), ''),
    order_delivered_customer_date =
        NULLIF(TRIM(order_delivered_customer_date), '');

SET SQL_SAFE_UPDATES = @previous_safe_updates;

SELECT
    COUNT(*) AS total_orders,
    SUM(order_approved_at IS NULL)
        AS null_approval_dates,
    SUM(order_delivered_carrier_date IS NULL)
        AS null_carrier_dates,
    SUM(order_delivered_customer_date IS NULL)
        AS null_delivery_dates
FROM orders;

-- Validate date formats before conversion

SELECT
    SUM(order_purchase_timestamp NOT REGEXP
        '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$')
        AS invalid_purchase_format,

    SUM(order_approved_at NOT REGEXP
        '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$')
        AS invalid_approval_format,

    SUM(order_delivered_carrier_date NOT REGEXP
        '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$')
        AS invalid_carrier_format,

    SUM(order_delivered_customer_date NOT REGEXP
        '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$')
        AS invalid_delivery_format,

    SUM(order_estimated_delivery_date NOT REGEXP
        '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$')
        AS invalid_estimated_format
FROM orders;

-- Convert order date columns to DATETIME

ALTER TABLE orders
    MODIFY COLUMN order_purchase_timestamp DATETIME,
    MODIFY COLUMN order_approved_at DATETIME,
    MODIFY COLUMN order_delivered_carrier_date DATETIME,
    MODIFY COLUMN order_delivered_customer_date DATETIME,
    MODIFY COLUMN order_estimated_delivery_date DATETIME;

    -- Verify orders table structure

DESCRIBE orders;

-- Check character lengths before data type conversion

SELECT
    COUNT(*) AS total_orders,
    MIN(CHAR_LENGTH(order_id)) AS min_order_id_length,
    MAX(CHAR_LENGTH(order_id)) AS max_order_id_length,
    MIN(CHAR_LENGTH(customer_id)) AS min_customer_id_length,
    MAX(CHAR_LENGTH(customer_id)) AS max_customer_id_length,
    MAX(CHAR_LENGTH(order_status)) AS max_status_length,
    COUNT(DISTINCT order_status) AS unique_statuses
FROM orders;

-- Convert TEXT columns to VARCHAR

ALTER TABLE orders
    MODIFY COLUMN order_id VARCHAR(32),
    MODIFY COLUMN customer_id VARCHAR(32),
    MODIFY COLUMN order_status VARCHAR(20);

-- Verify updated orders table structure

DESCRIBE orders;

-- Order status and date consistency validation

SELECT
    COUNT(*) AS total_orders,

    SUM(order_approved_at < order_purchase_timestamp)
        AS invalid_approval_dates,

    SUM(order_delivered_carrier_date < order_approved_at)
        AS invalid_carrier_dates,

    SUM(order_delivered_customer_date < order_delivered_carrier_date)
        AS invalid_delivery_dates,

    SUM(order_estimated_delivery_date < order_purchase_timestamp)
        AS invalid_estimated_dates,

    SUM(order_status = 'delivered'
        AND order_delivered_customer_date IS NULL)
        AS delivered_without_date,

    SUM(order_status <> 'delivered'
        AND order_delivered_customer_date IS NOT NULL)
        AS non_delivered_with_date

FROM orders;

-- Order status distribution

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders), 2
    ) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Correct spelling mistakes in product column names

ALTER TABLE products
    RENAME COLUMN product_name_lenght
        TO product_name_length,
    RENAME COLUMN product_description_lenght
        TO product_description_length;

DESCRIBE products;

SET @previous_safe_updates = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Replace missing product categories

UPDATE products
SET product_category_name = 'unknown'
WHERE product_category_name IS NULL
   OR TRIM(product_category_name) = '';

SET SQL_SAFE_UPDATES = @previous_safe_updates;

-- Verify product category cleaning

SELECT
    COUNT(*) AS total_products,
    SUM(NULLIF(TRIM(product_category_name), '') IS NULL)
        AS missing_categories,
    SUM(product_category_name = 'unknown')
        AS unknown_categories
FROM products;

SET @previous_safe_updates = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Replace zero product weights with NULL

UPDATE products
SET product_weight_g = NULL
WHERE product_weight_g = 0;

SET SQL_SAFE_UPDATES = @previous_safe_updates;

-- Verify cleaned product attributes

SELECT
    COUNT(*) AS total_products,
    SUM(product_weight_g = 0) AS zero_weight,
    SUM(product_weight_g IS NULL) AS missing_weight,
    SUM(product_length_cm IS NULL) AS missing_length,
    SUM(product_height_cm IS NULL) AS missing_height,
    SUM(product_width_cm IS NULL) AS missing_width,
    SUM(product_name_length IS NULL) AS missing_name_length,
    SUM(product_description_length IS NULL)
        AS missing_description_length,
    SUM(product_photos_qty IS NULL) AS missing_photos
FROM products;

-- Inspect zero payments and zero installments

SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM order_payments
WHERE payment_value = 0
   OR payment_installments = 0
ORDER BY payment_value, payment_installments;

SET @previous_safe_updates = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;

-- Replace zero installments with NULL

UPDATE order_payments
SET payment_installments = NULL
WHERE payment_installments = 0;

SET SQL_SAFE_UPDATES = @previous_safe_updates;

-- Verify payment data cleaning

SELECT
    COUNT(*) AS total_payments,
    SUM(payment_value = 0) AS zero_payments,
    SUM(payment_installments = 0) AS zero_installments,
    SUM(payment_installments IS NULL) AS missing_installments,
    SUM(payment_type = 'not_defined') AS undefined_payments
FROM order_payments;

-- Inspect geolocation table structure

SHOW CREATE TABLE geolocation;

-- Create cleaned geolocation table

CREATE TABLE geolocation_cleaned AS
SELECT DISTINCT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
FROM geolocation
WHERE geolocation_lat BETWEEN -34 AND 6
  AND geolocation_lng BETWEEN -74 AND -28;

-- Verify geolocation cleaning

SELECT
    (SELECT COUNT(*) FROM geolocation)
        AS original_records,
    (SELECT COUNT(*) FROM geolocation_cleaned)
        AS cleaned_records,
    (SELECT COUNT(DISTINCT geolocation_zip_code_prefix)
     FROM geolocation_cleaned)
        AS unique_zip_codes;

-- Final validation of cleaned geolocation table

SELECT
    COUNT(*) AS total_cleaned_records,

    COUNT(*) - COUNT(DISTINCT
        geolocation_zip_code_prefix,
        geolocation_lat,
        geolocation_lng,
        geolocation_city,
        geolocation_state
    ) AS duplicate_records,

    SUM(
        geolocation_lat NOT BETWEEN -34 AND 6
        OR geolocation_lng NOT BETWEEN -74 AND -28
    ) AS outside_brazil_range,

    COUNT(DISTINCT geolocation_zip_code_prefix)
        AS unique_zip_codes

FROM geolocation_cleaned;

-- Final record count verification after data cleaning

SELECT 'orders' AS table_name,
       COUNT(*) AS total_records FROM orders
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'product_category_translation',
       COUNT(*) FROM product_category_translation
UNION ALL
SELECT 'geolocation_cleaned',
       COUNT(*) FROM geolocation_cleaned
UNION ALL
SELECT 'orders_backup', COUNT(*) FROM orders_backup;

-- 04 | Keys and relationships

-- Add primary key to orders table

ALTER TABLE orders
ADD PRIMARY KEY (order_id);

DESCRIBE orders;

-- Add primary key to customers

ALTER TABLE customers
ADD PRIMARY KEY (customer_id);

-- Add primary key to products

ALTER TABLE products
ADD PRIMARY KEY (product_id);

-- Add primary key to sellers

ALTER TABLE sellers
ADD PRIMARY KEY (seller_id);

-- Add primary key to category translation

ALTER TABLE product_category_translation
ADD PRIMARY KEY (product_category_name);

-- Verify primary keys

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_KEY
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'ecommerce_analysis_portfolio'
  AND COLUMN_KEY = 'PRI'
ORDER BY TABLE_NAME;

-- Add composite primary key to order_items

ALTER TABLE order_items
ADD PRIMARY KEY (order_id, order_item_id);

-- Add composite primary key to order_payments

ALTER TABLE order_payments
ADD PRIMARY KEY (order_id, payment_sequential);

-- Add composite primary key to order_reviews

ALTER TABLE order_reviews
ADD PRIMARY KEY (review_id, order_id);

-- Verify all primary keys

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_KEY
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'ecommerce_analysis_portfolio'
  AND COLUMN_KEY = 'PRI'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- Validate referential integrity before adding foreign keys

SELECT 'Orders - Customers' AS relationship,
       COUNT(*) AS orphan_records
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT 'Order Items - Orders', COUNT(*)
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'Order Items - Products', COUNT(*)
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 'Order Items - Sellers', COUNT(*)
FROM order_items oi
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT 'Order Payments - Orders', COUNT(*)
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'Order Reviews - Orders', COUNT(*)
FROM order_reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Create foreign key between orders and customers

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customers
FOREIGN KEY (customer_id)
REFERENCES customers(customer_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_sellers
FOREIGN KEY (seller_id)
REFERENCES sellers(seller_id);

ALTER TABLE order_payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_reviews
ADD CONSTRAINT fk_reviews_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

-- Verify all foreign key relationships

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'ecommerce_analysis_portfolio'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

-- Check product categories without English translation

SELECT
    p.product_category_name,
    COUNT(*) AS total_products
FROM products p
LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name
WHERE t.product_category_name IS NULL
GROUP BY p.product_category_name
ORDER BY total_products DESC;

-- 05 | Business analysis (16 queries)

-- Overall business performance KPIs

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    COUNT(DISTINCT CASE
        WHEN o.order_status = 'delivered'
        THEN o.order_id
    END) AS delivered_orders,
    COUNT(DISTINCT CASE
        WHEN o.order_status = 'canceled'
        THEN o.order_id
    END) AS canceled_orders
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id;

-- Calculate financial performance KPIs for delivered orders; AOV excludes freight

SELECT
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price + oi.freight_value), 2)
        AS total_order_value,
    ROUND(SUM(oi.price) /
        COUNT(DISTINCT oi.order_id), 2)
        AS average_order_value,
    COUNT(*) AS total_products_sold,
    COUNT(DISTINCT oi.product_id)
        AS unique_products_sold
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';

-- Monthly revenue trends analysis

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
        AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS products_sold,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    ROUND(SUM(oi.freight_value), 2) AS monthly_freight,
    ROUND(SUM(oi.price) /
        COUNT(DISTINCT o.order_id), 2)
        AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_month
ORDER BY sales_month;

-- Month-over-month revenue growth analysis

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
            AS sales_month,
        ROUND(SUM(oi.price), 2) AS monthly_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY sales_month
),
revenue_comparison AS (
    SELECT
        sales_month,
        monthly_revenue,
        LAG(sales_month) OVER (
            ORDER BY sales_month
        ) AS previous_month,
        LAG(monthly_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    monthly_revenue,
    CASE
        WHEN PERIOD_DIFF(
            REPLACE(sales_month, '-', ''),
            REPLACE(previous_month, '-', '')
        ) = 1
        THEN previous_month_revenue
    END AS previous_month_revenue,
    CASE
        WHEN PERIOD_DIFF(
            REPLACE(sales_month, '-', ''),
            REPLACE(previous_month, '-', '')
        ) = 1
        THEN ROUND(
            (monthly_revenue - previous_month_revenue)
            / NULLIF(previous_month_revenue, 0) * 100, 2
        )
    END AS revenue_growth_percentage
FROM revenue_comparison
ORDER BY sales_month;

-- Yearly revenue performance analysis

SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS products_sold,
    ROUND(SUM(oi.price), 2) AS yearly_revenue,
    ROUND(SUM(oi.freight_value), 2) AS yearly_freight,
    ROUND(SUM(oi.price) /
        COUNT(DISTINCT o.order_id), 2)
        AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_year
ORDER BY sales_year;

-- Year-over-year revenue growth analysis
-- Compare January to August for both years

WITH yearly_sales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(oi.price), 2) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND YEAR(o.order_purchase_timestamp) IN (2017, 2018)
      AND MONTH(o.order_purchase_timestamp) BETWEEN 1 AND 8
    GROUP BY sales_year
),
yearly_comparison AS (
    SELECT
        sales_year,
        total_orders,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_year
        ) AS previous_year_revenue
    FROM yearly_sales
)
SELECT
    sales_year,
    total_orders,
    total_revenue,
    previous_year_revenue,
    ROUND(
        (total_revenue - previous_year_revenue)
        / NULLIF(previous_year_revenue, 0) * 100, 2
    ) AS yoy_growth_percentage
FROM yearly_comparison
ORDER BY sales_year;

-- Top 10 product categories by revenue

SELECT
    CASE
        WHEN p.product_category_name = 'unknown'
            THEN 'Unknown'
        WHEN p.product_category_name =
            'portateis_cozinha_e_preparadores_de_alimentos'
            THEN 'Portable Kitchen Appliances'
        WHEN p.product_category_name = 'pc_gamer'
            THEN 'Gaming PC'
        ELSE COALESCE(
            t.product_category_name_english,
            p.product_category_name
        )
    END AS product_category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS products_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_product_price
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY product_category
ORDER BY total_revenue DESC
LIMIT 10;

-- Top 10 performing sellers by revenue

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS products_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.price) /
        COUNT(DISTINCT oi.order_id), 2)
        AS average_order_value,
    ROUND(
        SUM(oi.price) * 100.0 /
        SUM(SUM(oi.price)) OVER (), 2
    ) AS revenue_contribution_percentage
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN sellers s
    ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;

-- State-wise sales performance analysis

SELECT
    c.customer_state AS state,
    COUNT(DISTINCT c.customer_unique_id)
        AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS products_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price) /
        COUNT(DISTINCT o.order_id), 2)
        AS average_order_value,
    ROUND(
        SUM(oi.price) * 100.0 /
        SUM(SUM(oi.price)) OVER (), 2
    ) AS revenue_contribution_percentage
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;

-- Customer purchase behaviour analysis

WITH customer_summary AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(*) AS total_products,
        SUM(oi.price) AS total_spending
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_unique_customers,
    ROUND(AVG(total_orders), 2)
        AS average_orders_per_customer,
    ROUND(AVG(total_products), 2)
        AS average_products_per_customer,
    ROUND(AVG(total_spending), 2)
        AS average_customer_spending,
    ROUND(MIN(total_spending), 2)
        AS minimum_customer_spending,
    ROUND(MAX(total_spending), 2)
        AS maximum_customer_spending,
    ROUND(SUM(total_spending), 2)
        AS total_customer_spending
FROM customer_summary;

-- Repeat customer analysis within the observed dataset period (not cohort retention)

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN total_orders = 1 THEN 1
        ELSE 0
    END) AS one_time_customers,

    SUM(CASE
        WHEN total_orders > 1 THEN 1
        ELSE 0
    END) AS repeat_customers,

    ROUND(
        SUM(CASE
            WHEN total_orders = 1 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS one_time_customer_percentage,

    ROUND(
        SUM(CASE
            WHEN total_orders > 1 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS repeat_customer_percentage,

    MAX(total_orders) AS maximum_orders_by_customer

FROM customer_orders;

-- Payment method performance analysis

SELECT
    op.payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT op.order_id) AS total_orders,
    ROUND(SUM(op.payment_value), 2)
        AS total_payment_value,
    ROUND(AVG(op.payment_value), 2)
        AS average_payment_value,
    ROUND(AVG(op.payment_installments), 2)
        AS average_installments,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS transaction_percentage,
    ROUND(
        SUM(op.payment_value) * 100.0 /
        SUM(SUM(op.payment_value)) OVER (), 2
    ) AS payment_value_percentage
FROM order_payments op
JOIN orders o
    ON op.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY op.payment_type
ORDER BY total_payment_value DESC;

-- Delivery performance and on-time delivery analysis

SELECT
    COUNT(*) AS valid_delivered_orders,

    ROUND(AVG(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )), 2) AS average_delivery_days,

    ROUND(AVG(DATEDIFF(
        order_estimated_delivery_date,
        order_purchase_timestamp
    )), 2) AS average_estimated_delivery_days,

    SUM(CASE
        WHEN order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN 1 ELSE 0
    END) AS on_time_orders,

    SUM(CASE
        WHEN order_delivered_customer_date
             > order_estimated_delivery_date
        THEN 1 ELSE 0
    END) AS late_orders,

    ROUND(
        SUM(CASE
            WHEN order_delivered_customer_date
                 <= order_estimated_delivery_date
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS on_time_delivery_percentage,

    ROUND(
        SUM(CASE
            WHEN order_delivered_customer_date
                 > order_estimated_delivery_date
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage

FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date
      >= order_purchase_timestamp
  AND order_estimated_delivery_date
      >= order_purchase_timestamp;

-- Customer satisfaction analysis

SELECT
    COUNT(*) AS total_reviews,

    ROUND(AVG(review_score), 2)
        AS average_review_score,

    SUM(CASE
        WHEN review_score IN (4, 5)
        THEN 1 ELSE 0
    END) AS positive_reviews,

    SUM(CASE
        WHEN review_score = 3
        THEN 1 ELSE 0
    END) AS neutral_reviews,

    SUM(CASE
        WHEN review_score IN (1, 2)
        THEN 1 ELSE 0
    END) AS negative_reviews,

    ROUND(
        SUM(CASE
            WHEN review_score IN (4, 5)
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS customer_satisfaction_percentage,

    ROUND(
        SUM(CASE
            WHEN review_score IN (1, 2)
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS dissatisfaction_percentage

FROM order_reviews
WHERE review_score BETWEEN 1 AND 5;

-- Analyze relationship between delivery and satisfaction

WITH order_review_summary AS (
    SELECT
        order_id,
        AVG(review_score) AS average_review_score
    FROM order_reviews
    WHERE review_score BETWEEN 1 AND 5
    GROUP BY order_id
),
delivery_reviews AS (
    SELECT
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date
                 <= o.order_estimated_delivery_date
            THEN 'On-time Delivery'
            ELSE 'Late Delivery'
        END AS delivery_status,
        r.average_review_score
    FROM orders o
    JOIN order_review_summary r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
      AND o.order_purchase_timestamp IS NOT NULL
      AND o.order_delivered_customer_date
          >= o.order_purchase_timestamp
      AND o.order_estimated_delivery_date
          >= o.order_purchase_timestamp
)
SELECT
    delivery_status,
    COUNT(*) AS total_reviewed_orders,

    ROUND(AVG(average_review_score), 2)
        AS average_review_score,

    ROUND(
        SUM(CASE
            WHEN average_review_score >= 4
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS satisfaction_percentage,

    ROUND(
        SUM(CASE
            WHEN average_review_score <= 2
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS dissatisfaction_percentage

FROM delivery_reviews
GROUP BY delivery_status
ORDER BY average_review_score DESC;

-- State-wise order cancellation analysis

SELECT
    c.customer_state AS state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(CASE
        WHEN o.order_status = 'canceled'
        THEN 1 ELSE 0
    END) AS canceled_orders,

    SUM(CASE
        WHEN o.order_status = 'unavailable'
        THEN 1 ELSE 0
    END) AS unavailable_orders,

    ROUND(
        SUM(CASE
            WHEN o.order_status = 'canceled'
            THEN 1 ELSE 0
        END) * 100.0 /
        COUNT(DISTINCT o.order_id), 2
    ) AS cancellation_rate,

    ROUND(
        SUM(CASE
            WHEN o.order_status IN (
                'canceled', 'unavailable'
            )
            THEN 1 ELSE 0
        END) * 100.0 /
        COUNT(DISTINCT o.order_id), 2
    ) AS canceled_unavailable_rate

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY canceled_orders DESC;

