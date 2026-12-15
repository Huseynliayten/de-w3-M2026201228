import duckdb
from sqlalchemy import create_engine, text

engine = create_engine("duckdb:///warehouse.db")

# 1. HƏSSAS YANAŞMA (f-string / string birləşdirmə - SQL Injection riski)
malicious_input = "Nəsimi' OR '1'='1"
vulnerable_sql = f"SELECT COUNT(*) FROM dim_people WHERE branch = '{malicious_input}'"

print("=== HƏSSAS SORĞU (String concatenation) ===")
print("SQL:", vulnerable_sql)
with duckdb.connect("warehouse.db", read_only=True) as con:
    print("Nəticə (bütün filialların oxucuları sızdı):", con.execute(vulnerable_sql).fetchone()[0])

# 2. TƏHLÜKƏSİZ YANAŞMA (Parametrləşdirilmiş sorğu)
safe_sql = text("SELECT COUNT(*) FROM dim_people WHERE branch = :branch_name")

print("\n=== TƏHLÜKƏSİZ SORĞU (Parameterized query) ===")
print("SQL:", safe_sql.text, "| Parametr:", malicious_input)
with engine.connect() as conn:
    safe_cnt = conn.execute(safe_sql, {"branch_name": malicious_input}).scalar()
    print("Nəticə (yalnız həmin sətirlə eyni olan filial adı, yəni 0):", safe_cnt)

    legit_cnt = conn.execute(safe_sql, {"branch_name": "Nəsimi"}).scalar()
    print("Normal axtarış ('Nəsimi'):", legit_cnt)
