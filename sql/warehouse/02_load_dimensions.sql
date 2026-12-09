

INSERT INTO warehouse.dim_seller (seller_id, seller_zip_code_prefix, seller_city, seller_state)
SELECT seller_id, seller_zip_code_prefix, seller_city, seller_state
FROM staging.sellers
ON CONFLICT (seller_id) DO UPDATE SET
    seller_zip_code_prefix = EXCLUDED.seller_zip_code_prefix,
    seller_city = EXCLUDED.seller_city,
    seller_state =  EXCLUDED.seller_state;



INSERT INTO warehouse.dim_customer (customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state)
SELECT customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state
FROM staging.customers
ON CONFLICT (customer_id) DO UPDATE SET
    customer_unique_id = EXCLUDED.customer_unique_id,
    customer_zip_code_prefix = EXCLUDED.customer_zip_code_prefix,
    customer_city = EXCLUDED.customer_city,
    customer_state = EXCLUDED.customer_state;
    

INSERT INTO warehouse.dim_product (
    product_id, product_category_name, product_category_name_english,
    product_name_length, product_description_length, product_photos_qty,
    product_weight_g, product_length_cm, product_height_cm, product_width_cm)
SELECT p.product_id,
       p.product_category_name,
       t.product_category_name_english,
       NULLIF(p.product_name_lenght, '')::numeric::int,
       NULLIF(p.product_description_lenght, '')::numeric::int,
       NULLIF(p.product_photos_qty, '')::numeric::int,
       NULLIF(p.product_weight_g, '')::numeric::int,
       NULLIF(p.product_length_cm, '')::numeric::int,
       NULLIF(p.product_height_cm, '')::numeric::int,
       NULLIF(p.product_width_cm, '')::numeric::int
FROM staging.products p
LEFT JOIN staging.category_translation t
       ON t.product_category_name = p.product_category_name
ON CONFLICT (product_id) DO UPDATE SET
    product_category_name         = EXCLUDED.product_category_name,
    product_category_name_english = EXCLUDED.product_category_name_english,
    product_name_length           = EXCLUDED.product_name_length,
    product_description_length    = EXCLUDED.product_description_length,
    product_photos_qty            = EXCLUDED.product_photos_qty,
    product_weight_g              = EXCLUDED.product_weight_g,
    product_length_cm             = EXCLUDED.product_length_cm,
    product_height_cm             = EXCLUDED.product_height_cm,
    product_width_cm              = EXCLUDED.product_width_cm;
