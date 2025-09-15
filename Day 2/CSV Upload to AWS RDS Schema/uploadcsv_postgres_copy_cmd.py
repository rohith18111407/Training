## Using PostgreSQL COPY Commmand

import psycopg2
import csv

# USER CONFIGURATION
host = 'siriusxm-db.cwxesagy8e4m.us-east-1.rds.amazonaws.com'
port = 5432
dbname = 'postgres'
user = 'postgres'
password = 'Changeme!123'

schema = 'Team1'
table = 'customers4'
csv_file_path = '/Users/presidio/Downloads/customers.csv'

try:
    # Connect to AWS RDS PostgreSQL
    conn = psycopg2.connect(
        host=host,
        port=port,
        dbname=dbname,
        user=user,
        password=password
    )
    print(" Connected successfully!")
    conn.autocommit = True

    with conn.cursor() as cur:
        #  1. Set schema
        cur.execute(f'SET search_path TO {schema};')

        #  2. Read CSV header
        with open(csv_file_path, "r") as f:
            reader = csv.reader(f)
            header = next(reader)  # first row → column names
        print(f" CSV Columns: {header}")

        #  3. Create table if not exists
        # Default all columns to TEXT for safety (you can adjust types later if needed)
        columns = ", ".join([f'"{col}" TEXT' for col in header])
        create_table_sql = f"""
        CREATE TABLE IF NOT EXISTS "{schema}"."{table}" (
            {columns}
        );
        """
        cur.execute(create_table_sql)
        print(f" Ensured table exists: {schema}.{table}")

        #  4. Load CSV into table
        print(f" Inserting data from CSV into '{schema}.{table}'...")
        with open(csv_file_path, "r") as f:
            next(f)  # Skip header
            cur.copy_expert(f"""
                COPY "{schema}"."{table}" ({", ".join(['"' + col + '"' for col in header])})
                FROM STDIN WITH CSV
            """, f)

        print(" CSV data inserted successfully.")

    conn.close()

except Exception as e:
    print(" Error:", e)
