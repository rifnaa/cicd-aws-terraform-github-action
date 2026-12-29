import json
import os
import boto3

from datetime import datetime, timezone
from boto3.dynamodb.types import TypeDeserializer

s3 = boto3.client("s3")
deserializer = TypeDeserializer()

BUCKET = os.environ["TARGET_BUCKET"]
PREFIX = "dynamodb-raw/items/"


def lambda_handler(event, context):
    processed = 0
    failures = []

    for record in event.get("Records", []):
        event_id = record["eventID"]

        try:
            if record["eventName"] not in ("INSERT", "MODIFY"):
                continue

            new_image = record["dynamodb"]["NewImage"]

            item = {
                key: deserializer.deserialize(value)
                for key, value in new_image.items()
            }

            # Decimal values must be converted before JSON serialization.
            def json_default(value):
                from decimal import Decimal

                if isinstance(value, Decimal):
                    return int(value) if value % 1 == 0 else float(value)

                if isinstance(value, set):
                    return sorted(value)

                raise TypeError(
                    f"Cannot serialize {type(value).__name__}"
                )

            item_id = str(item["id"])

            timestamp = datetime.now(timezone.utc).strftime(
                "%Y/%m/%d"
            )

            # Event ID ensures retries overwrite the same object.
            key = f"{PREFIX}{timestamp}/{event_id}.json"

            s3.put_object(
                Bucket=BUCKET,
                Key=key,
                Body=json.dumps(
                    {
                        "event_name": record["eventName"],
                        "event_id": event_id,
                        "item": item
                    },
                    default=json_default
                ),
                ContentType="application/json"
            )

            processed += 1

        except Exception as exc:
            print(f"Failed event {event_id}: {exc}")
            failures.append({"itemIdentifier": record["dynamodb"]["SequenceNumber"]})

    print(f"Processed {processed} records")

    return {"batchItemFailures": failures}