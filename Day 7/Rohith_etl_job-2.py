import sys
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.sql import functions as F
from pyspark.sql.functions import year, month, dayofmonth, col, quarter
from pyspark.sql.window import Window

args = getResolvedOptions(sys.argv, ['JOB_NAME'])
sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args['JOB_NAME'], args)

customers_df = spark.read.option("header", "true").csv("s3://siriusxm-practice-2025/Rohith/ecommerce-data/customers")
products_df  = spark.read.option("header", "true").csv("s3://siriusxm-practice-2025/Rohith/ecommerce-data/products/")
orders_df    = spark.read.json("s3://siriusxm-practice-2025/Rohith/ecommerce-data/orders")

customers_df = (
    customers_df
    .withColumnRenamed("CustomerID", "customer_id")
    .withColumnRenamed("Name", "name")
    .withColumnRenamed("Email", "email")
    .withColumnRenamed("Region", "region")
    .dropDuplicates(["customer_id"])
    .fillna("Unknown")
)

products_df = (
    products_df
    .withColumnRenamed("ProductID", "product_id")
    .withColumnRenamed("ProductName", "product_name")
    .withColumnRenamed("Category", "category")
    .dropDuplicates(["product_id"])
    .fillna("Unknown")
)

orders_df = (
    orders_df
    .withColumn("order_id", col("order_id").cast("int"))
    .withColumn("customer_id", col("customer_id").cast("int"))
    .withColumn("product_id", col("product_id").cast("int"))
    .withColumn("amount", col("amount").cast("double"))
    .withColumn("order_date", F.to_date("order_date", "yyyy-MM-dd"))
    .withColumn("order_year", year("order_date"))
    .withColumn("order_month", month("order_date"))
    .dropDuplicates(["order_id"])
)

processed_path = "s3://siriusxm-practice-2025/Rohith/ecommerce-data/processed"
customers_df.write.mode("overwrite").parquet(f"{processed_path}/customers/")
products_df.write.mode("overwrite").parquet(f"{processed_path}/products/")
orders_df.write.mode("overwrite").partitionBy("order_year", "order_month").parquet(f"{processed_path}/orders/")
orders_df = (
    orders_df
    .withColumn("order_day", dayofmonth("order_date"))
    .withColumn("order_quarter", quarter("order_date"))
    .withColumn("is_high_value_order", F.when(F.col("amount") > 500, True).otherwise(False))
)

cust_min_order = orders_df.groupBy("customer_id").agg(F.min("order_date").alias("first_order_date"))
orders_df = (
    orders_df.join(cust_min_order, "customer_id", "left")
    .withColumn("customer_tenure_days", F.datediff(F.col("order_date"), F.col("first_order_date")))
)

customers_df = customers_df.withColumn("email_domain", F.split("email", "@").getItem(1))

curated_df = (
    orders_df
    .join(customers_df, "customer_id", "inner")
    .join(products_df, "product_id", "inner")
)

# Business classification
curated_df = (
    curated_df
    .withColumn("revenue_category", F.when(F.col("amount") > 1000, "Platinum")
                                      .when(F.col("amount") > 500, "Gold")
                                      .when(F.col("amount") > 100, "Silver")
                                      .otherwise("Bronze"))
    .withColumn("order_channel", F.when(F.col("region") == "Online", "E-Commerce").otherwise("Retail"))
)

curated_path = "s3://siriusxm-practice-2025/Rohith/ecommerce-data/curated"
curated_df.write.mode("overwrite").partitionBy("order_year", "order_month").parquet(f"{curated_path}/orders_curated/")

window_spec = Window.partitionBy("customer_id").orderBy("order_date")
curated_df = curated_df.withColumn("order_rank", F.row_number().over(window_spec))
curated_df = curated_df.withColumn("running_total", F.sum("amount").over(window_spec))

top_products = (
    curated_df.groupBy("category", "product_id")
    .agg(F.sum("amount").alias("total_sales"))
    .withColumn("rank", F.dense_rank().over(Window.partitionBy("category").orderBy(F.desc("total_sales"))))
    .filter("rank <= 3")
)

daily_sales = curated_df.groupBy("order_date", "region").agg(F.sum("amount").alias("daily_sales"))

monthly_top_customers = (
    curated_df.groupBy("order_year", "order_month", "customer_id")
    .agg(F.sum("amount").alias("monthly_spend"))
    .withColumn("rank", F.dense_rank().over(Window.partitionBy("order_year", "order_month").orderBy(F.desc("monthly_spend"))))
    .filter("rank <= 10")
)

pivot_channel = curated_df.groupBy("customer_id").pivot("order_channel").agg(F.sum("amount"))

curated_df = curated_df.withColumn("suspicious_high_value", (F.col("amount") > 5000) & (F.col("category") == "Unknown"))


session_window = (
    curated_df
    .withColumn("prev_order_time", F.lag("order_date").over(window_spec))
    .withColumn("time_diff", F.unix_timestamp("order_date") - F.unix_timestamp("prev_order_time"))
    .withColumn("session_flag", F.when(F.col("time_diff") > 1800, 1).otherwise(0))
    .withColumn("session_id", F.sum("session_flag").over(window_spec))
)

rollup_df = (
    curated_df.rollup("order_year", "order_month", "category")
    .agg(F.sum("amount").alias("total_sales"))
    .orderBy("order_year", "order_month")
)

gold_path = "s3://siriusxm-practice-2025/Rohith/ecommerce-data/gold"
daily_sales.write.mode("overwrite").parquet(f"{gold_path}/daily_sales/")
monthly_top_customers.write.mode("overwrite").parquet(f"{gold_path}/monthly_top_customers/")
top_products.write.mode("overwrite").parquet(f"{gold_path}/top_products/")
pivot_channel.write.mode("overwrite").parquet(f"{gold_path}/pivot_channel/")
rollup_df.write.mode("overwrite").parquet(f"{gold_path}/rollup/")

job.commit()
