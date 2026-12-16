INSERT INTO warehouse.fact_order_items (
    order_id, order_item_id, customer_id, product_id, seller_id,
    purchase_date, order_status, shipping_limit_date, price, freight_value)

SELECT i.order_id,
i.order_item_id::int,
o.customer_id,
i.product_id,
i.seller_id,
o.order_purchase_timestamp::date,
o.order_status,
i.shipping_limit_date::timestamp,
i.price::numeric(10,2),
i.freight_value::numeric(10,2)
FROM staging.order_items i 
INNER JOIN staging.orders o on i.order_id = o.order_id 
WHERE NOT EXISTS (
    SELECT 1 FROM warehouse.rejected r
    WHERE r.source_table = 'staging.order_items'
        AND r.order_id = i.order_id
        AND r.order_item_id = i.order_item_id)
ON CONFLICT (order_id, order_item_id) DO UPDATE SET
    customer_id = EXCLUDED.customer_id,
    product_id = EXCLUDED.product_id,
    seller_id = EXCLUDED.seller_id, 
    purchase_date = EXCLUDED.purchase_date,
    order_status = EXCLUDED.order_status,
    shipping_limit_date = EXCLUDED.shipping_limit_date,
    price = EXCLUDED.price, 
    freight_value = EXCLUDED.freight_value;
