from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

spark.sql("""
CREATE OR REPLACE VIEW failed_job_tasks_vw AS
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

spark.sql("""
CREATE OR REPLACE VIEW job_failure_summary_vw AS
SELECT
    job_id,
    COUNT(*) AS failure_count
FROM system.lakeflow.job_task_run_timeline
WHERE result_state = 'FAILED'
GROUP BY job_id
""")

print("Dashboard views created")