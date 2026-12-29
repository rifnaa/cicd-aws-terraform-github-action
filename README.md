# Databricks Bronze, Silver and Gold CI/CD Pipeline

An end-to-end data engineering project that transforms source data in Databricks and exports curated CSV files to AWS S3. Terraform manages infrastructure and GitHub Actions orchestrates the pipeline.

## Architecture

1. **Bronze:** Source CSV stored in a Databricks Unity Catalog volume.
2. **Silver:** A Databricks PySpark job transforms the source into the Delta table `workspace.default.sample_transformed` and exports a CSV to a Unity Catalog volume.
3. **Gold:** A second PySpark job groups Silver records by `source_system`, calculates record counts and average days since last update, and saves `workspace.default.gold_source_summary`.
4. **Export:** The Gold job writes a CSV to a Unity Catalog volume. GitHub Actions downloads the Silver and Gold CSVs and uploads them to separate AWS S3 buckets.

## Technology

- Databricks Free Edition, PySpark, Delta Lake and Unity Catalog
- Terraform for infrastructure provisioning
- GitHub Actions for orchestration and CI/CD
- AWS S3 for exported data
- Databricks OAuth machine-to-machine authentication and AWS OIDC role assumption

## Key resources

| Resource | Location |
| --- | --- |
| Silver Delta table | `workspace.default.sample_transformed` |
| Gold Delta table | `workspace.default.gold_source_summary` |
| Silver export volume | `/Volumes/workspace/default/silver_export/sample_transformed/` |
| Gold export volume | `/Volumes/workspace/default/gold_export/gold_source_summary/` |
| Silver S3 CSV | `s3://rifnaa-databricks-silver-data/transformed/sample/sample_transformed.csv` |
| Gold S3 CSV | `s3://rifnaa-databricks-gold-data/transformed/gold/gold_source_summary.csv` |

## GitHub Actions workflow

Workflow: `.github/workflows/export-databricks-silver-s3.yml`

The workflow:

1. Authenticates to Databricks.
2. Finds and runs the Silver transformation job, then waits for success.
3. Runs the Gold aggregation job, then waits for success.
4. Downloads the Silver and Gold CSV files from Unity Catalog volumes.
5. Validates the exported files.
6. Assumes an AWS IAM role using GitHub OIDC.
7. Uploads each CSV to its respective S3 bucket and verifies the objects exist.

The workflow supports manual execution (`workflow_dispatch`) and runs on changes to its YAML file pushed to `feature/databricks-free-cicd`.

## Configuration

Configure the following GitHub repository settings before running the workflow:

| Type | Name | Purpose |
| --- | --- | --- |
| Variable | `DATABRICKS_CLIENT_ID` | Databricks service principal client ID |
| Secret | `DATABRICKS_CLIENT_SECRET` | Databricks service principal secret |
| Variable | `AWS_ROLE_ARN` | AWS IAM role trusted for GitHub OIDC |

The workflow also sets the Databricks workspace host, job names, volume paths, S3 destinations, and AWS region (`eu-west-2`). The Databricks identity must have appropriate job and volume permissions, and the AWS role must be able to write to both S3 buckets.

## Verify the outputs

Using the AWS CLI with suitable credentials:

~~~bash
aws s3 ls s3://rifnaa-databricks-silver-data/transformed/sample/
aws s3 ls s3://rifnaa-databricks-gold-data/transformed/gold/
aws s3 cp s3://rifnaa-databricks-gold-data/transformed/gold/gold_source_summary.csv -
~~~

The Gold CSV contains these columns:

- `source_system`
- `total_records`
- `avg_days_since_update`
- `gold_processed_at`

## Current project status

- Silver and Gold transformations have run successfully.
- The Gold CSV was verified in the Unity Catalog export volume.
- The Gold CSV is visible in the destination S3 bucket.

## Notes and future improvements

- The current workflow validates an expected count of three rows for each CSV. Replace hardcoded counts with dynamic validation as data volume grows.
- Ensure the Terraform-managed Gold notebook includes the CSV export step so scheduled or automated runs generate fresh output.
- Avoid committing credentials or secrets to the repository.
