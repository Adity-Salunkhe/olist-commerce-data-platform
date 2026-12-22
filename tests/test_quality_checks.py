from conftest import run_checks

def count_rejected(conn, rule_name, order_id):
    with conn.cursor() as cur:
        cur.execute(
            "SELECT count(*) FROM warehouse.rejected WHERE rule_name = %s AND order_id = %s",
            (rule_name, order_id))
        return cur.fetchone()[0]

def test_negative_price_is_rejected(conn):
    with conn.cursor() as cur:
        cur.execute(
            "INSERT INTO staging.order_items (order_id, order_item_id, product_id, seller_id, price, ingest_date)"
            "VALUES ('test_order','1','p1','s1','-5', current_date)")
    run_checks(conn)
    assert count_rejected(conn,"invalid_price","test_order") == 1
        
def test_duplicate_item_rejects_only_the_extra_copy(conn):
    insert_sql = (
        "INSERT INTO staging.order_items (order_id, order_item_id, product_id, seller_id, price, ingest_date) "
        "VALUES ('dup_order', '1', 'p1', 's1', '10.00', current_date)")
    with conn.cursor() as cur:
        cur.execute(insert_sql)
        cur.execute(insert_sql)          # the same key, a second time
    run_checks(conn)
    assert count_rejected(conn, "duplicate_key", "dup_order") == 1

def test_running_checks_twice_does_not_duplicate_rejects(conn):
    with conn.cursor() as cur:
        cur.execute(
            "INSERT INTO staging.order_items (order_id, order_item_id, product_id, seller_id, price, ingest_date) "
            "VALUES ('idem_order', '1', 'p1', 's1', '-5', current_date)")
    run_checks(conn)
    first = count_rejected(conn, "invalid_price", "idem_order")
    run_checks(conn)
    second = count_rejected(conn, "invalid_price", "idem_order")
    assert first == 1
    assert second == first