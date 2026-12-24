# Olist Commerce Data Platform:

This project is a local ELT pipeline for the Brazilian e-commerce data from the public Olist dataset (99,441 orders and 112,650 order items).  It splits the static files into daily drops to simulate a daily feed, preserves the source data in Parquet, loads PostgreSQL staging tables, checks data quality, and builds a star-schema warehouse for analytics.

## Architecture

```text
Olist CSV files (data/source)
   |                         |
   | split_into_daily_files  | load_staging.py (reference data)
   v                         v
data/inbox/{orders,order_items}/YYYY-MM-DD.csv     staging.customers / sellers /
   |                                               products / category_translation
   | ingest_daily.py -> replace partition -> Parquet            |
   v                                                            |
data/raw/{orders,order_items}/ingest_date=YYYY-MM-DD/*.parquet  |
   |                                                            |
   | load_staging.py (per date)                                 |
   v                                                            v
              PostgreSQL staging schema (all TEXT)
                         |
                         | 05_checks.sql
                         v
   reject / warn invalid rows --> warehouse.rejected / warehouse.dq_warnings
                         |
                         | dimension + fact SQL (upserts)
                         v
   warehouse star schema: dim_customer, dim_product, dim_seller, dim_date
                                  -> fact_order_items
```
`ingest_fx.py` loads BRL to INR exchange rates from the Frankfurter API (timeouts, retries with backoff). It runs on its own and is not yet connected to the warehouse.

## Prerequisites

Docker Desktop, Python 3.13 and Git. The commands below are PowerShell (Windows).

## How to run

Run these commands from the repository root.

### 1. Configure Python and PostgreSQL

```powershell
Copy-Item .env.example .env
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Edit `.env` and set `POSTGRES_USER`, `POSTGRES_PASSWORD`, and `POSTGRES_DB`. Keep `.env` out of Git.

### 2. Start PostgreSQL

```powershell
docker compose up -d
docker compose ps
```
The container should show `healthy`.

### 3. Get the data

Download "Brazilian E-Commerce Public Dataset by Olist" from Kaggle and unzip the CSV files into `data/source/`. Do not open or re-save the CSV files in Excel, because it rewrites the date format and breaks date validation.


### 4. Split the source files into daily partitions

```powershell
python src/split_into_daily_files.py
```

### 5. Backfill raw Parquet files and staging partitions

```powershell
python src/backfill.py
```

Use `python src/backfill.py --limit 5` for a small test backfill.

### 6. Load reference data and build the warehouse

```powershell
python src/load_staging.py customers
python src/load_staging.py sellers
python src/load_staging.py products
python src/load_staging.py category_translation
```

Then run the warehouse SQL files in this order.
Use the POSTGRES_USER and POSTGRES_DB values from your .env file

```powershell
Get-Content sql/warehouse/01_tables.sql | docker compose exec -T postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB>
Get-Content sql/warehouse/02_load_dimensions.sql | docker compose exec -T postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB>
Get-Content sql/warehouse/04_rejects.sql | docker compose exec -T postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB>
Get-Content sql/warehouse/05_checks.sql | docker compose exec -T postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB>
Get-Content sql/warehouse/03_load_fact.sql | docker compose exec -T postgres psql -U <POSTGRES_USER> -d <POSTGRES_DB>
```

Run the checks before the fact load so rejected order items are excluded from `warehouse.fact_order_items`.

### 7. Check the result

Expected: 99,441 rows in `staging.orders`, 112,650 in `staging.order_items` and in `warehouse.fact_order_items`, and 0 rows in `warehouse.rejected`. The checks log 8 warnings (delivered orders with no delivery date) in `warehouse.dq_warnings`.

### 8. Run tests

The tests use the running database and need steps 2 to 6 done first. Run them from the repository root:

```powershell
python -m pytest
```
Each test inserts a bad row inside a transaction and rolls it back, so the database is left unchanged.


## Design decisions

- **Idempotency:** Each daily Parquet partition is replaced, each staging date is deleted before re-insertion, and warehouse dimensions/facts use `ON CONFLICT` updates or do-nothing semantics. Re-running a date or SQL file does not intentionally create duplicate results.

- **ELT and a raw layer:** Data is first stored unchanged in partitioned Parquet and then loaded into PostgreSQL staging. SQL transformations happen inside the warehouse, preserving the original data so rules and models can be rebuilt without re-extracting the source.

- **Reject versus warn:** Rules that would break analytics or referential integrity reject rows. Rejected rows are kept in `warehouse.rejected` with the rule, reason, and original JSON; this provides evidence, supports reprocessing, and reveals source-quality problems. Non-breaking quality issues are warning-only in `warehouse.dq_warnings`.

- **Parquet:** Parquet is columnar and compressed, gives the pipeline partitioned append/replacement boundaries, preserves the data as it looked after extraction, and avoids repeatedly parsing large CSV files. It is also a portable raw format for future PySpark or object-storage ingestion.

## Project status

Built:
- Daily CSV partition splitting
- Partitioned Parquet ingestion
- FX rate API ingestion with retries
- Idempotent PostgreSQL staging loads and Reference-data loads
- Star-schema dimensions and fact table loaded with upserts
- Reject and warning tables with Data-quality SQL checks
- Transactional pytest coverage for key quality rules

Next:
- Airflow orchestration and scheduled backfills
- PySpark/Databricks transformations
- Cloud object storage
- GitHub Actions CI/CD