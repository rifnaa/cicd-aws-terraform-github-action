resource "databricks_directory" "cicd" {
  path = "/Shared/databricks-free-cicd"
}

resource "databricks_notebook" "demo" {
  path     = "${databricks_directory.cicd.path}/demo"
  language = "PYTHON"
  source   = "${path.module}/../notebooks/demo.py"
}

resource "databricks_job" "demo_job" {
  name = "databricks-free-cicd-job"

  task {
    task_key = "run_demo_notebook"

    notebook_task {
      notebook_path = databricks_notebook.demo.path
    }
  }
}

resource "databricks_notebook" "transform_sample" {
  path     = "${databricks_directory.cicd.path}/transform_sample"
  language = "PYTHON"
  source   = "${path.module}/../notebooks/transform_sample.py"
}

resource "databricks_job" "transform_sample_job" {
  name = "databricks-free-sample-transformation"

  task {
    task_key = "transform_sample"

    notebook_task {
      notebook_path = databricks_notebook.transform_sample.path
    }
  }
}


resource "databricks_notebook" "gold_aggregation" {
  path     = "${databricks_directory.cicd.path}/gold_aggregation"
  language = "PYTHON"
  source   = "${path.module}/../notebooks/gold_aggregation.py"
}

resource "databricks_job" "gold_aggregation_job" {
  name = "databricks-free-gold-aggregation"

  task {
    task_key = "aggregate_gold"

    notebook_task {
      notebook_path = databricks_notebook.gold_aggregation.path
    }
  }
}