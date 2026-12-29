# Databricks notebook source

from pyspark.sql import functions as F

# --------------------------------------------------
# 1. Configuration
# --------------------------------------------------

SOURCE_TABLE = "workspace.default.sample_transformed"

TARGET_TABLE = "workspace.default.gold_source_summary"

GOLD_EXPORT_PATH = (
    "/Volumes/workspace/default/gold_export/gold_source_summary"
)


# COMMAND ----------

# --------------------------------------------------
# 2. Read Silver Delta table
# --------------------------------------------------

df_silver = spark.table(SOURCE_TABLE)

silver_count = df_silver.count()

print(f"Silver row count: {silver_count}")

if silver_count == 0:
    raise ValueError("Silver table is empty. Gold processing stopped.")


# COMMAND ----------

# --------------------------------------------------
# 3. Perform Gold aggregation
# --------------------------------------------------

df_gold = (
    df_silver
    .groupBy("source_system")
    .agg(
        F.count("*").alias("total_records"),
        F.avg(
            F.col("difference_days_since_last_update").cast("double")
        ).alias("avg_days_since_update")
    )
    .withColumn(
        "gold_processed_at",
        F.current_timestamp()
    )
)

gold_count = df_gold.count()

print(f"Gold row count: {gold_count}")


# COMMAND ----------

# --------------------------------------------------
# 4. Save Gold Delta table
# --------------------------------------------------

(
    df_gold.write
    .format("delta")
    .mode("overwrite")
    .option("overwriteSchema", "true")
    .saveAsTable(TARGET_TABLE)
)

print(f"Gold Delta table saved: {TARGET_TABLE}")


# COMMAND ----------

# --------------------------------------------------
# 5. Read saved Gold Delta table
# --------------------------------------------------

df_gold_saved = spark.table(TARGET_TABLE)

print(f"Saved Gold row count: {df_gold_saved.count()}")

display(df_gold_saved)


# COMMAND ----------

# --------------------------------------------------
# 6. Export Gold data as CSV
# --------------------------------------------------

(
    df_gold_saved
    .coalesce(1)
)