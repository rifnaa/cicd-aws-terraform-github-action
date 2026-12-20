output "demo_dashboard_id" {
  description = "ID of the Terraform-deployed Databricks dashboard"
  value       = databricks_dashboard.new_demo.id
} 