
resource "aws_lambda_function" "notes" {
  function_name = "${var.project_name}-${var.environment}-notes-function"

  role = aws_iam_role.lambda_execution.arn

  handler = "app.lambda_handler"

  runtime = "python3.12"

  filename = "${path.module}/../../lambda/deployment.zip"

  source_code_hash = filebase64sha256(
    "${path.module}/../../lambda/deployment.zip"
  )

  timeout     = 10
  memory_size = 128

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.notes.name
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_permissions,
    aws_cloudwatch_log_group.lambda
  ]

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
