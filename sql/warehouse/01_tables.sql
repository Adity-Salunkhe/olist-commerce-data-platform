-- Warehouse star schema: dimensions first, then the fact table

CREATE TABLE IF NOT EXISTS warehouse.dim_seller (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city            TEXT,
    seller_state           TEXT
);

CREATE TABLE IF NOT EXISTS warehouse.dim_product (
    product_id                    TEXT PRIMARY KEY,
    product_category_name         TEXT,
    product_category_name_english TEXT,
    product_name_length           INTEGER,
    product_description_length    INTEGER,
    product_photos_qty            INTEGER,
    product_weight_g              INTEGER,
    product_length_cm             INTEGER,
    product_height_cm             INTEGER,
    product_width_cm              INTEGER
);

CREATE TABLE IF NOT EXISTS warehouse.dim_customer (
    customer_id              TEXT PRIMARY KEY,
    customer_unique_id       TEXT,
    customer_zip_code_prefix TEXT,
    customer_city            TEXT,
    customer_state           TEXT
);

CREATE TABLE IF NOT EXISTS warehouse.dim_date (
    date_key     DATE PRIMARY KEY,
    year         INTEGER,
    month        INTEGER,
    day          INTEGER,
    day_name     TEXT,
    week_of_year INTEGER,
    is_weekend   BOOLEAN
);

CREATE TABLE IF NOT EXISTS warehouse.fact_order_items (
    order_id            TEXT,
    order_item_id       INTEGER,
    customer_id         TEXT REFERENCES warehouse.dim_customer (customer_id),
    product_id          TEXT REFERENCES warehouse.dim_product (product_id),
    seller_id           TEXT REFERENCES warehouse.dim_seller (seller_id),
    purchase_date       DATE REFERENCES warehouse.dim_date (date_key),
    order_status        TEXT,
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

-- dim_date has no source file, so generate it
INSERT INTO warehouse.dim_date (date_key, year, month, day, day_name, week_of_year, is_weekend)
SELECT d::date,
       EXTRACT(YEAR FROM d)::int,
       EXTRACT(MONTH FROM d)::int,
       EXTRACT(DAY FROM d)::int,
       TRIM(TO_CHAR(d, 'Day')),
       EXTRACT(WEEK FROM d)::int,
       EXTRACT(ISODOW FROM d) IN (6, 7)
FROM generate_series('2016-09-01'::date, '2018-12-31'::date, interval '1 day') AS d
ON CONFLICT (date_key) DO NOTHING;