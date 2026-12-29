import json
import logging
import uuid

import boto3
from botocore.exceptions import ClientError


logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table("items")


def lambda_handler(event, context):

    headers = {
        "Content-Type": "application/json"
    }

    # Validate request body
    try:
        body = json.loads(event.get("body") or "{}")

    except (json.JSONDecodeError, TypeError):
        return {
            "statusCode": 400,
            "headers": headers,
            "body": json.dumps({
                "message": "Invalid JSON request body"
            })
        }

    if not isinstance(body, dict):
        return {
            "statusCode": 400,
            "headers": headers,
            "body": json.dumps({
                "message": "Request body must be a JSON object"
            })
        }

    name = body.get("name")
    email = body.get("email")

    if (
        not isinstance(name, str)
        or not name.strip()
        or not isinstance(email, str)
        or not email.strip()
    ):
        return {
            "statusCode": 400,
            "headers": headers,
            "body": json.dumps({
                "message": "Valid name and email are required"
            })
        }

    # Create DynamoDB item
    item = {
        "id": str(uuid.uuid4()),
        "name": name.strip(),
        "email": email.strip()
    }

    try:
        table.put_item(Item=item)

        return {
            "statusCode": 201,
            "headers": headers,
            "body": json.dumps(item)
        }

    except ClientError:
        logger.exception("Failed to save DynamoDB item")

        return {
            "statusCode": 500,
            "headers": headers,
            "body": json.dumps({
                "message": "Internal server error"
            })
        }