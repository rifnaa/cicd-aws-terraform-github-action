CONTEXT_FOLDER = "dynamodb_pipeline"

BRONZE_PATH = "s3://rifnaa-s3-target-buck/dynamodb-raw/items/"

CATALOG = "workspace"
SCHEMA = "default"

BRONZE_TABLE = f"{CATALOG}.{SCHEMA}.dynamodb_bronze"
SILVER_TABLE = f"{CATALOG}.{SCHEMA}.dynamodb_silver"
GOLD_TABLE = f"{CATALOG}.{SCHEMA}.dynamodb_gold"