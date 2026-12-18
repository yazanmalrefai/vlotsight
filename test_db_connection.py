import getpass
import psycopg

password = getpass.getpass("PostgreSQL password: ")

with psycopg.connect(
    host="localhost",
    port=5432,
    dbname="voltsight",
    user="postgres",
    password=password,
    connect_timeout=10
) as conn:
    conn.read_only = True
    with conn.cursor() as cur:
        cur.execute("SELECT current_database(), current_user")
        print("Connected:", cur.fetchone())

        cur.execute("SELECT COUNT(*) FROM public.meter")
        print("Meters:", cur.fetchone()[0])

print("Database connection OK")
