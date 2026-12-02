import argparse
import logging
import sys
from pathlib import Path
from datetime import datetime


import pandas as pd

DATASETS = {
    "orders": {
        "columns":{
            "order_id","customer_id","order_status","order_purchase_timestamp",
            "order_approved_at","order_delivered_carrier_date",
            "order_delivered_customer_date","order_estimated_delivery_date"
        },
    },
    "order_items": {
        "columns": {
            "order_id", "order_item_id", "product_id" , "seller_id", "shipping_limit_date", "price", "freight_value"
        }
    }               
}

INBOX = Path("data/inbox")
# INBOX = Path("data/inbox/orders")
# RAW = Path("data/raw/orders")
# EXPECTED_COLUMNS = {
#     "order_id", "customer_id","order_status", "order_purchase_timestamp",
#     "order_approved_at", "order_delivered_carrier_date",
#     "order_delivered_customer_date","order_estimated_delivery_date",
# }


logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s: %(message)s")
log = logging.getLogger(__name__)


def ingest(dataset,date):
    try:
        datetime.strptime(date, "%Y-%m-%d")
    except ValueError:
        raise ValueError(f"Invalid date: {date!r}. Expected YYYY-MM-DD.") from None
    src = INBOX /dataset / f"{date}.csv"
    if not src.exists():
        raise FileNotFoundError(f"Input file not found:{src}")


    df = pd.read_csv(src,dtype=str)
    if len(df) == 0:
        log.warning("No rows found in %s", src)
    log.info("Read %d rows of %s from %s", len(df), dataset, src)


    # missing = EXPECTED_COLUMNS - set(df.columns)
    missing = DATASETS[dataset]["columns"] -set(df.columns)
    if missing:
        raise ValueError(f"Missing expected columns in {dataset}: {sorted(missing)}")
        
    out_dir = Path("data/raw") / dataset / f"ingest_date={date}"
    out_dir.mkdir(parents=True, exist_ok=True)
    for old in out_dir.glob("*.parquet"):
        old.unlink()
    df.to_parquet(out_dir / f"{dataset}.parquet", index=False)
    log.info("Wrote %d rows to %s", len(df), out_dir)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("dataset", choices=list(DATASETS))
    parser.add_argument("date", help="YYYY-MM-DD")
    args = parser.parse_args()
    try:
        ingest(args.dataset, args.date)
    except(FileNotFoundError, ValueError) as exc:
        log.error("%s", exc)
        sys.exit(1)

if __name__ == "__main__":
    main()