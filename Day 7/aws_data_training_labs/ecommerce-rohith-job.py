import sys
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.sql import functions as F

## @params: [JOB_NAME]
args = getResolvedOptions(sys.argv, ['JOB_NAME'])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session

customers_dyf = glueContext.create_dynamic_frame.from_catalog(
    database="aws-glue-rohith-db",
    table_name="customers"
)

orders_dyf = glueContext.create_dynamic_frame.from_catalog(
    database="aws-glue-rohith-db",
    table_name="orders"
)

products_dyf = glueContext.create_dynamic_frame.from_catalog(
    database="aws-glue-rohith-db",
    table_name="products"
)

# Convert to Spark DataFrame for SQL
customers_df = customers_dyf.toDF()
orders_df = orders_dyf.toDF()
products_df = products_dyf.toDF()

customers_df.createOrReplaceTempView("customers")
orders_df.createOrReplaceTempView("orders")
products_df.createOrReplaceTempView("products")

orders_df_customers_df_joined = orders_df.join(customers_df,on="customer_id",how="inner")
orders_df_customers_df_products_joined = orders_df_customers_df_joined.join(products_df,on="product_id",how="inner")

orders_df_customers_df_products_joined.filter(F.col("amount")>100)\
                                      .withColumn("order_year",F.year(F.col("order_date")))\
                                      .show()

# spark.sql("SELECT * FROM customers LIMIT 10").show()

job = Job(glueContext)
job.init(args['JOB_NAME'], args)
job.commit()