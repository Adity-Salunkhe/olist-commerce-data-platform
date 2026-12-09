import argparse
import logging 
import sys
from pathlib import Path

from sqlalchemy.exc import SQLAlchemyError

import ingest_daily
import load_staging

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s: %(message)s")
log = logging.getLogger(__name__)
DATASETS = ["orders","order_items"]

def dates_for(dataset):
    folder = Path("data/inbox")/dataset
    return sorted(p.stem for p in folder.glob("*.csv"))

def backfill(dataset, limit=None):
    dates = dates_for(dataset)
    if not dates:
        raise FileNotFoundError(f"No input files found for {dataset}")
    ok = 0
    failed = []
    for date in dates[:limit]:
        try:
            ingest_daily.ingest(dataset,date)
            load_staging.load(dataset, date)
            ok += 1
        except (FileNotFoundError, ValueError, SQLAlchemyError) as exc:
            log.error("%s %s failed: %s", dataset, date, exc)
            failed.append(date)
    return ok, failed

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--limit", type=int, help="only the first N dates, for testing")
    args = parser.parse_args()

    any_failed = False
    for dataset in DATASETS:
        try:
            ok, failed = backfill(dataset, args.limit)
            log.info("%s: %d succeeded, %d failed %s", dataset, ok, len(failed),failed)
            any_failed = any_failed or bool(failed)
        except FileNotFoundError as exc:
            log.error("%s", exc)
            sys.exit(1)
            
    sys.exit(1 if any_failed else 0)

if __name__ == "__main__":
    main()
