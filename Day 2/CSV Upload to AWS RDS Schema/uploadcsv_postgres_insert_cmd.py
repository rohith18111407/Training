import psycopg2
import pandas as pd

# ================== CONFIG ==================
# Update these with your AWS RDS PostgreSQL details
DB_HOST = "siriusxm-db.cwxesagy8e4m.us-east-1.rds.amazonaws.com"
DB_PORT = "5432"
DB_NAME = "postgres"
DB_USER = "postgres"
DB_PASS = "Changeme!123"

# Schema and Table
SCHEMA_NAME = "Team1"
TABLE_NAME = "customers4"

# CSV file path (local system)
CSV_FILE_PATH = "/Users/presidio/Downloads/customers.csv"
# ============================================

try:
    # Connect to PostgreSQL
    conn = psycopg2.connect(
        host=DB_HOST,
        port=DB_PORT,
        dbname=DB_NAME,
        user=DB_USER,
        password=DB_PASS
    )
    conn.autocommit = True
    cur = conn.cursor()
    print(" Connected to Aurora PostgreSQL successfully!")

    # Load CSV into Pandas DataFrame
    df = pd.read_csv(CSV_FILE_PATH)

    # Dynamically generate CREATE TABLE statement from CSV columns
    columns = ", ".join([f'"{col}" TEXT' for col in df.columns])
    create_table_query = f"""
    CREATE TABLE IF NOT EXISTS "{SCHEMA_NAME}"."{TABLE_NAME}" (
        id SERIAL PRIMARY KEY,
        {columns}
    );
    """
    cur.execute(create_table_query)
    print(f" Table {SCHEMA_NAME}.{TABLE_NAME} is ready!")

    # Insert data row by row
    for i, row in df.iterrows():
        placeholders = ", ".join(["%s"] * len(row))
        insert_query = f"""
        INSERT INTO "{SCHEMA_NAME}"."{TABLE_NAME}" ({', '.join([f'"{col}"' for col in df.columns])})
        VALUES ({placeholders});
        """
        cur.execute(insert_query, tuple(row))

    print(f" {len(df)} rows inserted successfully into {SCHEMA_NAME}.{TABLE_NAME}")

except Exception as e:
    print(" Error:", e)

finally:
    if 'cur' in locals():
        cur.close()
    if 'conn' in locals():
        conn.close()
