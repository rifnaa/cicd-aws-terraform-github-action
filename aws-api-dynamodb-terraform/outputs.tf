output "table_name" {
  value = aws_dynamodb_table.items.name
}

output "api_url" {
  value = aws_apigatewayv2_stage.default.invoke_url
}