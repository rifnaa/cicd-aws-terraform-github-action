# DynamoDB to Databricks Lakeflow ETL

## Data flow

**Postman → API Gateway → DynamoDB → DynamoDB Streams → Lambda → S3 → Auto Loader → Bronze → Silver → Gold**

1. Send a PUT request from Postman to API Gateway.
2. API Gateway invokes Lambda to write the item to DynamoDB.
3. DynamoDB Streams emits the item change; a consumer Lambda writes the event JSON to S3.
4. Databricks Auto Loader reads new JSON files from `s3://rifnaa-s3-target-buck/dynamodb-raw/items/`.
5. Lakeflow processes the data into:
   - **Bronze:** `workspace.default.dynamodb_bronze` (raw events)
   - **Silver:** `workspace.default.dynamodb_silver` (flattened, validated events)
   - **Gold:** `workspace.default.dynamodb_gold` (event counts and unique item counts)

## Important: manual execution

**The GitHub Actions deployment workflow does not run the Databricks ETL pipeline.** There are two separate manual steps:

### A. Deploy code or Terraform changes (only when changed)

1. Commit changes to the feature branch and merge the pull request into `main`.
2. In GitHub, open **Actions → Deploy DynamoDB Lakeflow ETL Pipeline** (`.github/workflows/deploy-dynamodb-etl.yml`).
3. Choose **Run workflow**, select `main`, and start it.
4. Confirm Terraform apply succeeds and reports no unexpected destroys or replacements.

### B. Process new DynamoDB events (after new data arrives)

1. Send a new PUT request using Postman.
2. Confirm the event JSON is present under the S3 raw-data prefix.
3. Open Databricks **Jobs & Pipelines → dynamodb-bronze-silver-gold-pipeline**.
4. Click **Start** and wait for **Succeeded**.
5. Check the Gold results with:

```sql
SELECT * FROM workspace.default.dynamodb_gold;
```

> The Lakeflow pipeline is configured with `continuous = false` and has no schedule. New S3 events will not appear in Bronze, Silver, or Gold until the pipeline is triggered. You do **not** need to rerun GitHub Actions for every new event unless you changed deployment code or configuration.

## Project files

- `notebooks/bronze.py`: Auto Loader and Bronze streaming table
- `notebooks/silver.py`: Silver transformation
- `notebooks/gold.py`: Gold materialized view
- `utils/config.py`: Shared settings
- `../aws-dynamodb-etl-terraform/`: Terraform workspace files and Lakeflow pipeline resource
- `../.github/workflows/deploy-dynamodb-etl.yml`: Manual GitHub Actions deployment

## Verify all layers

```sql
SELECT COUNT(*) AS bronze_events FROM workspace.default.dynamodb_bronze;
SELECT COUNT(*) AS silver_events FROM workspace.default.dynamodb_silver;
SELECT * FROM workspace.default.dynamodb_gold;
```

The Gold metrics count events, not necessarily the current number of items in DynamoDB. Repeated updates to an item can create multiple events.
