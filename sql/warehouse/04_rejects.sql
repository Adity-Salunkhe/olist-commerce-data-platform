CREATE TABLE IF NOT EXISTS warehouse.rejected (
    reject_id     BIGSERIAL PRIMARY KEY,
    source_table  TEXT NOT NULL,
    order_id      TEXT,
    order_item_id TEXT,
    rule_name     TEXT NOT NULL,
    reason        TEXT NOT NULL,
    raw_row       JSONB NOT NULL,
    rejected_at   TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE NULLS NOT DISTINCT (source_table, order_id, order_item_id, rule_name)
);

CREATE TABLE IF NOT EXISTS warehouse.dq_warnings (
    warning_id    BIGSERIAL PRIMARY KEY,
    source_table  TEXT NOT NULL,
    order_id      TEXT,
    order_item_id TEXT,
    rule_name     TEXT NOT NULL,
    reason        TEXT NOT NULL,
    raw_row       JSONB NOT NULL,
    warned_at     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE NULLS NOT DISTINCT (source_table, order_id, order_item_id, rule_name)
);