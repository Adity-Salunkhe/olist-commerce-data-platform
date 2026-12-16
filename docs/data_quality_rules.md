<!-- Rules -->

<!-- Rule 1 -->
Rule 1: price must be a number greater than 0
Why: a zero, negative or non-numeric price distorts revenue totals.
Action: Reject. Save the row in the rejects table with reason "invalid price".

<!-- Rule 2 -->
Rule 2: delivery date must not be earlier than the purchase date (empty is allowed)
Why: a delivery before the purchase means a timestamp error, and delivery-time reports would be wrong. An empty delivery date is normal for orders not yet delivered.
Action: Warn. Load the row and log it with reason "delivery before purchase", because revenue is not affected.

<!-- Rule 3 -->
Rule 3: order_status must be one of: delivered, shipped, canceled, unavailable, invoiced, processing, created, approved. A "delivered" order must have a delivery date.
Why: an unknown status or a delivered order with no delivery date makes delivered-versus-pending counts unreliable.
Action: Warn. Load the row and log it with reason "unknown status" or "delivered without date".


<!-- Rule -4 -->
Rule 4: (order_id, order_item_id) must be unique
Why: duplicates would double-count items and revenue.
Action: Reject the extra copies, keep one row, and save the rest in the rejects table with reason "duplicate key".


<!-- Rule 5 -->
Rule 5: required keys must not be empty and must exist in their dimension (customer_id, product_id, seller_id)
Why: a fact row with no customer, product or seller can't be analysed, and the foreign key would reject it anyway.
Action: Reject. Save the row in the rejects table with reason "missing or unknown key".


One question, in one line: why store rejected rows in a table instead of just deleting them?



Your answer on rejects: your conclusion is right. Keep the bad rows instead of deleting them. The reason isn't foreign keys, though. A rejected row never enters the warehouse, so nothing points at it. The real reasons are the ones an interviewer wants:

Evidence. You can show exactly what was wrong, and when.
Fixing and reprocessing. If the source corrects the data, or you fix a rule, you can re-run the rejected rows instead of asking for the data again.
Trust. You can report "99.9% of rows passed", and a quiet jump in rejects is an early warning that the source feed has a problem.