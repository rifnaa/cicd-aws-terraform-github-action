data "archive_file" "put_item_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/put_item.py"
  output_path = "${path.module}/lambda/put_item.zip"
}

data "archive_file" "get_item_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/get_item.py"
  output_path = "${path.module}/lambda/get_item.zip"
}

resource "aws_lambda_function" "put_item" {
  function_name = "put-item"

  filename = data.archive_file.put_item_zip.output_path

  source_code_hash = data.archive_file.put_item_zip.output_base64sha256

  role    = aws_iam_role.lambda_role.arn
  runtime = "python3.13"

  handler = "put_item.lambda_handler"
}

resource "aws_lambda_function" "get_item" {
  function_name = "get-item"

  filename = data.archive_file.get_item_zip.output_path

  source_code_hash = data.archive_file.get_item_zip.output_base64sha256

  role    = aws_iam_role.lambda_role.arn
  runtime = "python3.13"

  handler = "get_item.lambda_handler"
}