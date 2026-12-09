from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

spark.sql("""
USE CATALOG workspace
""")

spark.sql("""
USE SCHEMA etl_dashboard_alert
""")

spark.sql("""
CREATE OR REPLACE TABLE failed_job_tasks AS
SELECT
    workspace_id,
    job_id,
    run_id,
    task_key,
    result_state,
    period_start_time,
    period_end_time
FROM system.lakeflow.job_task_run_timeline
WHERE result_state = 'FAILED'
""")

print("Table workspace.etl_dashboard_alert.failed_job_tasks created")