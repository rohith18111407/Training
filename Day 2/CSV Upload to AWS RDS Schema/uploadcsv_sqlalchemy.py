# Use of SqlAlchemy and pandas

import pandas as pd
from sqlalchemy import create_engine, text

FILENAME = "/Users/presidio/Downloads/order_items.csv"
TABLE_NAME = "order_items"
SCHEMA_NAME = "Team1"

DB_USERNAME = "postgres"
DB_PASSWORD = "Changeme!123"
DB_HOST = "siriusxm-db.cwxesagy8e4m.us-east-1.rds.amazonaws.com"
DB_PORT = "5432"
DB_NAME = "postgres"

if FILENAME.endswith(".csv"):
    df = pd.read_csv(FILENAME)
elif FILENAME.endswith(".xlsx"):
    df = pd.read_excel(FILENAME)
else:
    raise ValueError(" File type not supported. Use CSV or Excel.")

print(" Data Preview:")
print(df.head())

engine = create_engine(
    f"postgresql+psycopg2://{DB_USERNAME}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

with engine.connect() as conn:
    conn.execute(text(f"CREATE SCHEMA IF NOT EXISTS {SCHEMA_NAME}"))

df.to_sql(
    TABLE_NAME,
    engine,
    schema=SCHEMA_NAME,
    if_exists="append",
    index=False
)

print(f" Successfully uploaded '{FILENAME}' to {SCHEMA_NAME}.{TABLE_NAME}")
