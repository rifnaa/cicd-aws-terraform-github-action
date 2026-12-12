import json
import boto3
import uuid

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table("items")

def lambda_handler(event, context):

    body = json.loads(event["body"])

    item = {
        "id": str(uuid.uuid4()),
        "name": body["name"],
        "email": body["email"]
    }

    table.put_item(Item=item)

    return {
        "statusCode": 200,
        "body": json.dumps(item)
    }