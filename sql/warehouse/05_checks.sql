-- <!-- Rule 1 -->
-- Rule 1: price must be a number greater than 0
-- Why: a zero, negative or non-numeric price distorts revenue totals.
-- Action: Reject. Save the row in the rejects table with reason "invalid price".

INSERT INTO warehouse.rejected (source_table, order_id, order_item_id, rule_name, reason, raw_row)
SELECT 'staging.order_items', i.order_id, i.order_item_id,
       'invalid_price', 'price missing, non-numeric or not greater than 0', to_jsonb(i)
FROM staging.order_items i
WHERE CASE WHEN i.price ~ '^[0-9]+(\.[0-9]+)?$' THEN i.price::numeric <= 0 ELSE TRUE END
ON CONFLICT DO NOTHING;

-- <!-- Rule 2 -->
-- Rule 2: delivery date must not be earlier than the purchase date (empty is allowed)
-- Why: a delivery before the purchase means a timestamp error, and delivery-time reports would be wrong. An empty delivery date is normal for orders not yet delivered.
-- Action: Warn. Load the row and log it with reason "delivery before purchase", because revenue is not affected.
INSERT INTO warehouse.dq_warnings (source_table, order_id, order_item_id, rule_name, reason, raw_row)
SELECT 'staging.orders', o.order_id, NULL, 'delivery_before_purchase',
       'delivery date earlier than purchase date', to_jsonb(o)
FROM staging.orders o
WHERE NULLIF(o.order_delivered_customer_date, '') IS NOT NULL
  AND NULLIF(o.order_delivered_customer_date, '')::timestamp < NULLIF(o.order_purchase_timestamp, '')::timestamp
ON CONFLICT DO NOTHING;

-- Rule 3: order_status must be one of: delivered, shipped, canceled, unavailable, invoiced, processing, created, approved.
--         A "delivered" order must have a delivery date.
-- Why: an unknown status or a delivered order with no delivery date makes delivered-versus-pending counts unreliable.
-- Action: Warn. Load the row and log it with reason "unknown status" or "delivered without date".

INSERT INTO warehouse.dq_warnings (source_table, order_id, order_item_id, rule_name, reason, raw_row)
SELECT 'staging.orders', o.order_id, NULL, 'unknown_status',
       'order_status missing or not in allowed list', to_jsonb(o)
FROM staging.orders o
WHERE o.order_status IS NULL
   OR o.order_status NOT IN ('delivered', 'shipped', 'canceled', 'unavailable',
                             'invoiced', 'processing', 'created', 'approved')
UNION ALL
SELECT 'staging.orders', o.order_id, NULL, 'delivered_without_date',
       'order_status is delivered but delivery date is empty', to_jsonb(o)
FROM staging.orders o
WHERE o.order_status = 'delivered'
  AND NULLIF(o.order_delivered_customer_date, '') IS NULL
ON CONFLICT DO NOTHING;


-- Rule 4: (order_id, order_item_id) must be unique
-- Why: duplicates would double-count items and revenue.
-- Action: Reject the extra copies, keep one row, and save the rest in the rejects table with reason "duplicate key".

INSERT INTO warehouse.rejected (source_table, order_id, order_item_id, rule_name, reason, raw_row)
SELECT 'staging.order_items', d.order_id, d.order_item_id,
       'duplicate_key', 'duplicate (order_id, order_item_id)', to_jsonb(d) - 'rn'
FROM (
    SELECT i.*,
           ROW_NUMBER() OVER (PARTITION BY i.order_id, i.order_item_id
                              ORDER BY i.loaded_at) AS rn
    FROM staging.order_items i
) d
WHERE d.rn > 1
ON CONFLICT DO NOTHING;

-- 
-- <!-- Rule 5 -->
-- Rule 5: required keys must not be empty and must exist in their dimension (customer_id, product_id, seller_id)
-- Why: a fact row with no customer, product or seller can't be analysed, and the foreign key would reject it anyway.
-- Action: Reject. 

INSERT INTO warehouse.rejected (source_table, order_id, order_item_id, rule_name, reason, raw_row)
SELECT 'staging.order_items', i.order_id, i.order_item_id,
       'missing_foreign_key',
       'customer_id, product_id or seller_id missing or not found in dimension',
       to_jsonb(i)
FROM staging.order_items i
LEFT JOIN staging.orders o ON o.order_id = i.order_id
WHERE COALESCE(o.customer_id, '') = ''
   OR COALESCE(i.product_id, '') = ''
   OR COALESCE(i.seller_id, '')  = ''
   OR NOT EXISTS (SELECT 1 FROM warehouse.dim_customer c WHERE c.customer_id = o.customer_id)
   OR NOT EXISTS (SELECT 1 FROM warehouse.dim_product  p WHERE p.product_id  = i.product_id)
   OR NOT EXISTS (SELECT 1 FROM warehouse.dim_seller   s WHERE s.seller_id   = i.seller_id)
ON CONFLICT DO NOTHING;


