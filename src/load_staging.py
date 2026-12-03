import argparse
import logging
import os
import sys
from pathlib import Path

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.exc import SQLAlchemyError
from datetime import datetime

TABLES = {
    "orders": [
        "order_id", "customer_id", "order_status", "order_purchase_timestamp",
        "order_approved_at", "order_delivered_carrier_date",
        "order_delivered_customer_date", "order_estimated_delivery_date",
    ],
    "order_items": ["order_id", "order_item_id", "product_id" , "seller_id", "shipping_limit_date", "price", "freight_value"],  
}

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s: %(message)s")
log = logging.getLogger(__name__)


def make_engine():
    load_dotenv()
    user = os.environ["POSTGRES_USER"]
    password = os.environ["POSTGRES_PASSWORD"]
    db = os.environ["POSTGRES_DB"]
    return create_engine(f"postgresql+psycopg2://{user}:{password}@localhost:5432/{db}")


def create_table_sql(dataset):
    cols = ", ".join(f"{c} TEXT" for c in TABLES[dataset])
    return (f"CREATE TABLE IF NOT EXISTS staging.{dataset} ("
            f"{cols}, ingest_date DATE NOT NULL, loaded_at TIMESTAMPTZ DEFAULT now())")


def load(dataset, date):
    try:
        datetime.strptime(date, "%Y-%m-%d")
    except ValueError:
        raise ValueError(f"Invalid date: {date!r}. Expected YYYY-MM-DD.") from None
    
    src = Path("data/raw") / dataset / f"ingest_date={date}" / f"{dataset}.parquet"
    if not src.exists():
        raise FileNotFoundError(f"Parquet file not found: {src}")

    df = pd.read_parquet(src)
    df["ingest_date"] = date                      
    log.info("Read %d rows from %s", len(df), src)

    engine = make_engine()
    with engine.begin() as conn:                   # ONE transaction: all or nothing
        conn.execute(text(create_table_sql(dataset)))
        conn.execute(text(f"DELETE FROM staging.{dataset} WHERE ingest_date = :d"),
                     {"d": date})
        df.to_sql(dataset, conn, schema="staging", if_exists="append", index=False)
    log.info("Loaded %d rows into staging.%s for %s", len(df), dataset, date)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("dataset", choices=list(TABLES))
    parser.add_argument("date", help="YYYY-MM-DD")
    args = parser.parse_args()
    try:
        load(args.dataset, args.date)
    except (FileNotFoundError, ValueError, SQLAlchemyError) as exc:
        log.error("%s", exc)
        sys.exit(1)

if __name__ == "__main__":
    main()