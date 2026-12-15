from datetime import timedelta
import pandas as pd
from sqlalchemy import create_engine, text

SID = 2026201228
DOM = "kitabxana"
engine = create_engine("duckdb:///warehouse.db")

df_changes = pd.read_csv(f"{DOM}_changes_{SID}.csv")
df_changes["changed_at"] = pd.to_datetime(df_changes["changed_at"]).dt.date
df_changes = df_changes.sort_values(["changed_at", "person_id"]).reset_index(drop=True)

with engine.begin() as conn:
    for ch in df_changes.itertuples(index=False):
        pid = int(ch.person_id)
        new_branch = ch.new_branch
        new_plan = ch.new_plan
        chg_date = ch.changed_at

        cur = conn.execute(
            text("""
                SELECT person_key, name, branch, plan, valid_from
                FROM dim_people
                WHERE person_id = :pid AND is_current = TRUE
                ORDER BY valid_from DESC
                LIMIT 1
            """),
            {"pid": pid},
        ).fetchone()

        if cur is None:
            continue

        if cur.branch == new_branch and cur.plan == new_plan:
            continue

        prev_end = chg_date - timedelta(days=1)
        if prev_end < cur.valid_from:
            prev_end = cur.valid_from

        conn.execute(
            text("""
                UPDATE dim_people
                SET valid_to = :prev_end, is_current = FALSE
                WHERE person_key = :pkey
            """),
            {"prev_end": prev_end, "pkey": cur.person_key},
        )

        conn.execute(
            text("""
                INSERT INTO dim_people (person_id, name, branch, plan, valid_from, valid_to, is_current)
                VALUES (:pid, :name, :branch, :plan, :vfrom, DATE '9999-12-31', TRUE)
            """),
            {
                "pid": pid,
                "name": cur.name,
                "branch": new_branch,
                "plan": new_plan,
                "vfrom": chg_date,
            },
        )

    conn.execute(text("DELETE FROM fact_events"))

    df_events = pd.read_csv(f"{DOM}_events_{SID}.csv")
    df_events["event_date"] = pd.to_datetime(df_events["event_date"]).dt.date

    branch_map = {
        r.branch_name: r.branch_key
        for r in conn.execute(text("SELECT branch_key, branch_name FROM dim_branch")).fetchall()
    }
    item_map = {
        r.item_id: (r.item_key, float(r.price))
        for r in conn.execute(text("SELECT item_key, item_id, price FROM dim_items")).fetchall()
    }
    people_rows = conn.execute(
        text("SELECT person_key, person_id, valid_from, valid_to FROM dim_people")
    ).fetchall()

    for ev in df_events.itertuples(index=False):
        ev_date = ev.event_date
        date_key = int(ev_date.strftime("%Y%m%d"))
        pid = int(ev.person_id)
        qty = int(ev.quantity)
        item_key, unit_price = item_map[int(ev.item_id)]
        branch_key = branch_map[ev.branch]
        total_amount = round(unit_price * qty, 2)

        matched_pkey = None
        for pr in people_rows:
            if pr.person_id == pid and pr.valid_from <= ev_date <= pr.valid_to:
                matched_pkey = pr.person_key
                break

        if matched_pkey is None:
            matched_pkey = next(pr.person_key for pr in people_rows if pr.person_id == pid)

        conn.execute(
            text("""
                INSERT INTO fact_events
                    (event_id, date_key, person_key, item_key, branch_key, quantity, unit_price, total_amount)
                VALUES
                    (:eid, :dkey, :pkey, :ikey, :bkey, :qty, :uprice, :tamt)
            """),
            {
                "eid": int(ev.event_id),
                "dkey": date_key,
                "pkey": matched_pkey,
                "ikey": item_key,
                "bkey": branch_key,
                "qty": qty,
                "uprice": unit_price,
                "tamt": total_amount,
            },
        )

with engine.connect() as conn:
    total_people_rows = conn.execute(text("SELECT COUNT(*) FROM dim_people")).scalar()
    active_people_rows = conn.execute(text("SELECT COUNT(*) FROM dim_people WHERE is_current = TRUE")).scalar()
    fact_cnt = conn.execute(text("SELECT COUNT(*) FROM fact_events")).scalar()
    print(f"dim_people cemi setir: {total_people_rows}, aktiv (is_current=TRUE): {active_people_rows}")
    print(f"fact_events setir sayi: {fact_cnt}")
