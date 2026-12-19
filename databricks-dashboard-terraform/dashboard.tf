resource "databricks_dashboard" "new_demo" {
  display_name = "new-demo-dashboard-terraform"

  warehouse_id = var.warehouse_id

  serialized_dashboard = file(
    "${path.module}/../dashboards/new-terraform-demo-dashboard.lvdash.json"
  )

  parent_path       = "/Shared/Dashboards"
  embed_credentials = false
}