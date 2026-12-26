# Databricks notebook source

print("Hello from Databricks Free Edition!")

# COMMAND ----------

df = spark.range(1, 6)
display(df)