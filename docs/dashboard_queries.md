# Pipeline Dashboard Queries

## failed-pipelines

```sql
SELECT
    job_id,
    task_key,
    result_state,
    period_start_time,
    period_end_time
FROM system.lakeflow.job_task_run_timeline
order by period_start_time desc limit 10
--WHERE result_state = 'FAILED'
```

## total_failed_pipelines

```sql
SELECT
    result_state,
    COUNT(*) AS failure_count
FROM system.lakeflow.job_task_run_timeline
--WHERE result_state = 'FAILED'
GROUP BY result_state
ORDER BY failure_count DESC
```