from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.table(
    name="dynamodb_silver",
    comment="Cleaned and flattened DynamoDB records"
)
def dynamodb_silver():

    return (
        spark.readStream.table("dynamodb_quality_view").filter(F.col("is_valid")).select(
            F.col("event_id"),
            F.col("event_name"),
            F.col("item.id").alias("id"),
            F.col("item.name").alias("name"),
            F.col("item.email").alias("email"),
            F.col("ingested_at")
        )
        .filter(F.col("id").isNotNull())
        .dropDuplicates(["event_id"])
    )