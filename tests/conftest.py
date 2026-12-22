import os
from pathlib import Path

import psycopg2
import pytest
from dotenv import load_dotenv

CHECKS_SQL = Path("sql/warehouse/05_checks.sql").read_text()

@pytest.fixture
def conn():
    load_dotenv()
    connection = psycopg2.connect(
        host="localhost", port=5432,
        dbname=os.getenv("POSTGRES_DB"),
        user=os.getenv("POSTGRES_USER"),
        password=os.getenv("POSTGRES_PASSWORD"),
    )
    yield connection              #test runs here
    connection.rollback()         # then everything the test did is undone 
    connection.close()     


def run_checks(conn):
    with conn.cursor() as cur:
        cur.execute(CHECKS_SQL)