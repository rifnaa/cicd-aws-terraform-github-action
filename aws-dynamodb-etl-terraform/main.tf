# --------------------------------------------------
# 1. Databricks workspace directories
# --------------------------------------------------

resource "databricks_directory" "pipeline_root" {
  path = "/Shared/dynamodb_pipeline"
}

resource "databricks_directory" "notebooks" {
  path = "${databricks_directory.pipeline_root.path}/notebooks"
}

resource "databricks_directory" "utils" {
  path = "${databricks_directory.pipeline_root.path}/utils"
}


# --------------------------------------------------
# 2. Python package initialization
# --------------------------------------------------

resource "databricks_workspace_file" "pipeline_init" {
  path = "${databricks_directory.pipeline_root.path}/__init__.py"

  content_base64 = base64encode("# DynamoDB pipeline package\n")
}

resource "databricks_workspace_file" "utils_init" {
  path = "${databricks_directory.utils.path}/__init__.py"

  content_base64 = base64encode("# Shared utilities package\n")
}


# --------------------------------------------------
# 3. Upload shared configuration
# --------------------------------------------------

resource "databricks_workspace_file" "config" {
  path = "${databricks_directory.utils.path}/config.py"

  source = "${path.module}/../dynamodb_pipeline/utils/config.py"
}


# --------------------------------------------------
# 4. Upload Bronze pipeline source
# --------------------------------------------------

resource "databricks_workspace_file" "bronze" {
  path = "${databricks_directory.notebooks.path}/bronze.py"

  source = "${path.module}/../dynamodb_pipeline/notebooks/bronze.py"
}


# --------------------------------------------------
# 5. Lakeflow Spark Declarative Pipeline
# --------------------------------------------------

resource "databricks_pipeline" "dynamodb_bronze" {

  name = "dynamodb-bronze-silver-gold-pipeline"

  catalog    = "workspace"
  schema     = "default"
  serverless = true

  # Manually triggered execution
  continuous = false

  # Parent directory of dynamodb_pipeline
  root_path = "/Workspace/Shared"

  library {
    file {
      path = databricks_workspace_file.bronze.path
    }
  }

  # Silver source
  library {
    file {
      path = databricks_workspace_file.silver.path
    }
  }
  # Gold source
  library {
    file {
      path = databricks_workspace_file.gold.path
    }
  }

  depends_on = [
    databricks_workspace_file.pipeline_init,
    databricks_workspace_file.utils_init,
    databricks_workspace_file.config
  ]
}

resource "databricks_workspace_file" "silver" {
  path = "${databricks_directory.notebooks.path}/silver.py"

  source = "${path.module}/../dynamodb_pipeline/notebooks/silver.py"
}

resource "databricks_workspace_file" "gold" {
  path = "${databricks_directory.notebooks.path}/gold.py"

  source = "${path.module}/../dynamodb_pipeline/notebooks/gold.py"
}