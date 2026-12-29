# Databricks notebook source

from pyspark.sql import functions as F

# Read CSV from Unity Catalog volume
source_path = "/Volumes/workspace/default/raw_data/sample.csv"

df = spark.read.csv(
    source_path,
    header=True,
    inferSchema=True
)

# Count source records
source_count = df.count()
print(f"Source row count: {source_count}")

# Basic transformation
df_transformed = (
    df
    .withColumn(
        "source_system",
        F.upper(F.trim(F.col("source_system")))
    )
    .withColumn(
        "processed_at",
        F.current_timestamp()
    )
)

# Count transformed records
transformed_count = df_transformed.count()
print(f"Transformed row count: {transformed_count}")

# Save transformed data to Unity Catalog
df_transformed.write \
    .format("delta") \
    .mode("overwrite") \
    .option("overwriteSchema", "true") \
    .saveAsTable("workspace.default.sample_transformed")

display(df_transformed)

# COMMAND ----------

# Export transformed records to Unity Catalog volume
export_path = "/Volumes/workspace/default/silver_export/sample_transformed"

df_transformed.coalesce(1) \
    .write \
    .mode("overwrite") \
    .option("header", "true") \
    .csv(export_path)

print(f"Export completed: {export_path}")
print(f"Exported rows: {df_transformed.count()}")