# Reading the schema from AWS RDS

import json
import psycopg2

def lambda_handler(event, context):
    try:
        #  Directly specifying DB connection details here
        conn = psycopg2.connect(
            host="siriusxm-db.cwxesagy8e4m.us-east-1.rds.amazonaws.com",
            database="postgres",
            user="postgres",
            password="Changeme!123",
            port=5432
        )

        cur = conn.cursor()

        # Get schemas
        cur.execute("SELECT schema_name FROM information_schema.schemata;")
        schemas = [row[0] for row in cur.fetchall()]

        # Get tables for each schema
        schema_tables = {}
        for schema in schemas:
            cur.execute("""
                SELECT table_name 
                FROM information_schema.tables 
                WHERE table_schema = %s;
            """, (schema,))
            tables = [row[0] for row in cur.fetchall()]
            schema_tables[schema] = tables

        cur.close()
        conn.close()

        return {
            'statusCode': 200,
            'body': json.dumps(schema_tables)
        }

    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps(str(e))
        }
