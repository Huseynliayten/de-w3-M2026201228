from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, text

SID = 2026201228
DOM = "kitabxana"
DB_PATH = Path("warehouse.db")

if DB_PATH.exists():
    DB_PATH.unlink()

engine = create_engine("duckdb:///warehouse.db")

with engine.begin() as conn:
    ddl = Path("schema.sql").read_text(encoding="utf-8")
    for stmt in [s.strip() for s in ddl.split(";") if s.strip()]:
        conn.execute(text(stmt))

    conn.execute(text("""
        INSERT INTO dim_date
        SELECT
            CAST(strftime(d, '%Y%m%d') AS INT) AS date_key,
            CAST(d AS DATE) AS full_date,
            EXTRACT(year FROM d) AS year,
            EXTRACT(month FROM d) AS month,
            strftime(d, '%B') AS month_name,
            EXTRACT(dow FROM d) AS day_of_week,
            EXTRACT(dow FROM d) IN (0, 6) AS is_weekend
        FROM range(DATE '2026-01-01', DATE '2027-01-01', INTERVAL 1 DAY) AS t(d)
    """))

    df_people = pd.read_csv(f"{DOM}_people_{SID}.csv")
    df_items = pd.read_csv(f"{DOM}_items_{SID}.csv")
    df_events = pd.read_csv(f"{DOM}_events_{SID}.csv")

    branches = sorted(set(df_people["branch"]).union(set(df_events["branch"])))
    for b in branches:
        conn.execute(
            text("INSERT INTO dim_branch (branch_name) VALUES (:b)"),
            {"b": b},
        )

    for row in df_people.itertuples(index=False):
        conn.execute(
            text("""
                INSERT INTO dim_people (person_id, name, branch, plan, valid_from, valid_to, is_current)
                VALUES (:pid, :name, :branch, :plan, DATE '2026-01-01', DATE '9999-12-31', TRUE)
            """),
            {"pid": int(row.person_id), "name": row.name, "branch": row.branch, "plan": row.plan},
        )

    for row in df_items.itertuples(index=False):
        conn.execute(
            text("""
                INSERT INTO dim_items (item_id, title, category, price)
                VALUES (:iid, :title, :cat, :price)
            """),
            {
                "iid": int(row.item_id),
                "title": row.title,
                "cat": row.category,
                "price": float(row.price),
            },
        )

with engine.connect() as conn:
    for tbl in ["dim_date", "dim_branch", "dim_people", "dim_items"]:
        cnt = conn.execute(text(f"SELECT COUNT(*) FROM {tbl}")).scalar()
        print(f"{tbl}: {cnt}")
