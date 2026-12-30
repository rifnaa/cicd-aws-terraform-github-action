import sys
from pathlib import Path

from pyspark import pipelines as dp
from pyspark.sql import functions as F
from pyspark.sql.types import (
    StructType,
    StructField,
    StringType
)

# -------------------------------------------------
# 1. Resolve project using context_folder
# -------------------------------------------------

context_folder = "dynamodb_pipeline"

# Databricks workspace deployment root
workspace_root = Path("/Workspace/Shared")

project_dir = workspace_root / context_folder

if not project_dir.is_dir():
    raise RuntimeError(
        f"Cannot locate project folder: {project_dir}"
    )

# Add parent directory for package imports
project_parent = str(project_dir.parent)

if project_parent not in sys.path:
    sys.path.insert(0, project_parent)

from dynamodb_pipeline.utils.config import BRONZE_PATH


# -------------------------------------------------
# 2. Define DynamoDB event schema
# -------------------------------------------------

event_schema = StructType([
    StructField("event_id", StringType(), True),
    StructField("event_name", StringType(), True),
    StructField(
        "item",
        StructType([
            StructField("id", StringType(), True),
            StructField("name", StringType(), True),
            StructField("email", StringType(), True)
        ]),
        True
    )
])


# -------------------------------------------------
# 3. Auto Loader temporary view
# -------------------------------------------------

@dp.temporary_view(
    name="dynamodb_raw_view",
    comment="DynamoDB JSON events from AWS S3"
)
def dynamodb_raw_view():

    return (
        spark.readStream
        .format("cloudFiles")
        .option("cloudFiles.format", "json")
        .option("cloudFiles.schemaEvolutionMode", "none")
        .schema(event_schema)
        .load(BRONZE_PATH)
    )


# -------------------------------------------------
# 4. Final Bronze streaming table
# -------------------------------------------------

@dp.table(
    name="dynamodb_bronze",
    comment="Bronze streaming table for DynamoDB events"
)
def dynamodb_bronze():

    return (
        spark.readStream.table("dynamodb_raw_view")
        .select(
            F.col("event_id"),
            F.col("event_name"),
            F.col("item"),
            F.current_timestamp().alias("ingested_at")
        )
    )

# -------------------------------------------------
# 5. Data quality validation
# -------------------------------------------------

@dp.temporary_view(
    name="dynamodb_quality_view",
    comment="Validate DynamoDB events before Silver processing"
)
def dynamodb_quality_view():

    return (
        spark.readStream.table("dynamodb_bronze")
        .withColumn(
            "is_valid",
            (
                F.col("item.id").isNotNull()
                & F.col("item.name").isNotNull()
                & F.col("item.email").isNotNull()
                & F.col("item.email").rlike(
                    r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"
                )
            )
        )
    )


# -------------------------------------------------
# 6. Quarantine invalid records
# -------------------------------------------------

@dp.table(
    name="dynamodb_quarantine",
    comment="Invalid DynamoDB events that failed quality checks"
)
def dynamodb_quarantine():

    return (
        spark.readStream.table("dynamodb_quality_view")
        .filter(~F.col("is_valid"))
        .withColumn(
            "quarantine_reason",
            F.lit("Missing required fields or invalid email")
        )
    )