# Databricks notebook source

from pyspark.sql import functions as F

SOURCE_TABLE = "workspace.default.sample_transformed"
TARGET_TABLE = "workspace.default.gold_source_summary"

# Read Silver Delta table
df_silver = spark.table(SOURCE_TABLE)

silver_count = df_silver.count()
print(f"Silver row count: {silver_count}")

# Aggregate records by source system
df_gold = (
    df_silver
    .groupBy("source_system")
    .agg(
        F.count("*").alias("total_records"),
        F.avg(
            F.col("difference_days_since_last_update").cast("double")
        ).alias("avg_days_since_update")
    )
    .withColumn("gold_processed_at", F.current_timestamp())
)

gold_count = df_gold.count()
print(f"Gold row count: {gold_count}")

# Save Gold Delta table
df_gold.write \
    .format("delta") \
    .mode("overwrite") \
    .option("overwriteSchema", "true") \
    .saveAsTable(TARGET_TABLE)

display(df_gold)