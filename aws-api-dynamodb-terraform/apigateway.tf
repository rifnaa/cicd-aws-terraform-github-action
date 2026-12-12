resource "aws_apigatewayv2_api" "api" {
  name          = "items-api"
  protocol_type = "HTTP"
}

#Lambda integration
resource "aws_apigatewayv2_integration" "put_item" {

  api_id = aws_apigatewayv2_api.api.id

  integration_type = "AWS_PROXY"

  integration_uri = aws_lambda_function.put_item.invoke_arn

  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_integration" "get_item" {

  api_id = aws_apigatewayv2_api.api.id

  integration_type = "AWS_PROXY"

  integration_uri = aws_lambda_function.get_item.invoke_arn

  payload_format_version = "2.0"
}

#Routes
resource "aws_apigatewayv2_route" "put_item" {

  api_id = aws_apigatewayv2_api.api.id

  route_key = "PUT /items"

  target = "integrations/${aws_apigatewayv2_integration.put_item.id}"
}

resource "aws_apigatewayv2_route" "get_item" {

  api_id = aws_apigatewayv2_api.api.id

  route_key = "GET /items/{id}"

  target = "integrations/${aws_apigatewayv2_integration.get_item.id}"
}

#Stage
resource "aws_apigatewayv2_stage" "default" {

  api_id = aws_apigatewayv2_api.api.id

  name = "$default"

  auto_deploy = true
}

#Lambda permissions
resource "aws_lambda_permission" "put_item" {

  statement_id = "AllowExecutionFromAPIGatewayPut"

  action = "lambda:InvokeFunction"

  function_name = aws_lambda_function.put_item.function_name

  principal = "apigateway.amazonaws.com"
}

resource "aws_lambda_permission" "get_item" {

  statement_id = "AllowExecutionFromAPIGatewayGet"

  action = "lambda:InvokeFunction"

  function_name = aws_lambda_function.get_item.function_name

  principal = "apigateway.amazonaws.com"
}

