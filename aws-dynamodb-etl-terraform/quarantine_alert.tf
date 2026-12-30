resource "databricks_alert_v2" "quarantine_alert" {

  display_name = "DynamoDB Quarantine Alert"

  warehouse_id = "920b78aafdbf9bea"

  parent_path = "/Workspace/Shared"

  query_text = <<-SQL
    SELECT COUNT(*) AS quarantine_count
    FROM workspace.default.dynamodb_quarantine
    WHERE is_valid = false
  SQL

  evaluation = {
    source = {
      name = "quarantine_count"
    }

    comparison_operator = "GREATER_THAN"

    threshold = {
      value = {
        double_value = 0
      }
    }

    empty_result_state = "OK"

    notification = {
      subscriptions = [
        {
          user_email = var.alert_email
        }
      ]

      notify_on_ok      = false
      retrigger_seconds = 86400
    }
  }

  schedule = {
    quartz_cron_schedule = "0 0 9 * * ?"
    timezone_id          = "Europe/London"
    pause_status         = "PAUSED"
  }
}