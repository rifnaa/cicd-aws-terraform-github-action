from pyspark import pipelines as dp
from pyspark.sql import functions as F


@dp.materialized_view(
    name="dynamodb_gold",
    comment="Gold reporting metrics aggregated by DynamoDB event type"
)
def dynamodb_gold():

    return (
        spark.read.table("dynamodb_silver")
        .groupBy("event_name")
        .agg(
            F.count("*").alias("total_events"),
            F.countDistinct("id").alias("unique_items")
        )
        .withColumn("last_refreshed_at", F.current_timestamp())
    )