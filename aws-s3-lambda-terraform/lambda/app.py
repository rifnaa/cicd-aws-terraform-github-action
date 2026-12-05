import logging
import os
import urllib.parse

import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")
TARGET_BUCKET = os.environ["TARGET_BUCKET"]


def lambda_handler(event, context):
    """Copy each S3 object in the event to the configured target bucket."""
    records = event.get("Records", [])
    if not records:
        logger.warning("Event contained no S3 records")
        return {"statusCode": 200, "body": "No records to process"}

    for record in records:
        if record.get("eventSource") != "aws:s3":
            logger.warning("Skipping non-S3 event record")
            continue

        source_bucket = record["s3"]["bucket"]["name"]
        object_key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])

        if source_bucket == TARGET_BUCKET:
            raise ValueError("Source and target buckets must be different")

        logger.info(
            "Copying s3://%s/%s to s3://%s/%s",
            source_bucket, object_key, TARGET_BUCKET, object_key
        )

        s3.copy_object(
            CopySource={"Bucket": source_bucket, "Key": object_key},
            Bucket=TARGET_BUCKET,
            Key=object_key,
        )

    return {"statusCode": 200, "body": "S3 object copy completed"}
