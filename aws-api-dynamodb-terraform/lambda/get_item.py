import json
import logging

import boto3
from botocore.exceptions import ClientError


logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table("items")


def lambda_handler(event, context):

    path_parameters = event.get("pathParameters") or {}
    item_id = path_parameters.get("id")

    if not item_id:
        return {
            "statusCode": 400,
            "headers": {
                "Content-Type": "application/json"
            },
            "body": json.dumps({
                "message": "Missing item ID"
            })
        }

    try:
        response = table.get_item(
            Key={"id": item_id}
        )

        item = response.get("Item")

        if item is None:
            return {
                "statusCode": 404,
                "headers": {
                    "Content-Type": "application/json"
                },
                "body": json.dumps({
                    "message": "Item not found"
                })
            }

        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json"
            },
            "body": json.dumps(item, default=str)
        }

    except ClientError:
        logger.exception("Failed to retrieve DynamoDB item")

        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json"
            },
            "body": json.dumps({
                "message": "Internal server error"
            })
        }