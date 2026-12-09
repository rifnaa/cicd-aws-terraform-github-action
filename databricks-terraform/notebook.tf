resource "databricks_notebook" "customer_dashboard" {
  path     = "/Shared/customer_dashboard"
  language = "PYTHON"

  source = "${path.module}/notebooks/customer_dashboard.py"
}