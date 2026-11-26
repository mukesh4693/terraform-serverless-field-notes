# 1. Create an HTTP API
resource "aws_apigatewayv2_api" "notes" {
  name          = "${var.project_name}-${var.environment}-http-api"
  protocol_type = "HTTP"

  # Allow the frontend to call the API.
  # "*" is temporary for development.
  # We will restrict this when the frontend is deployed.
  cors_configuration {
    allow_origins = [
      "http://${aws_s3_bucket_website_configuration.frontend.website_endpoint}"
    ]

    allow_methods = [
      "GET",
      "POST",
      "OPTIONS"
    ]

    allow_headers = [
      "content-type"
    ]

    max_age = 300
  }

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# 2. Connect API Gateway to Lambda
resource "aws_apigatewayv2_integration" "lambda" {
  api_id = aws_apigatewayv2_api.notes.id

  integration_type   = "AWS_PROXY"
  integration_uri    = aws_lambda_function.notes.invoke_arn
  integration_method = "POST"

  payload_format_version = "2.0"
  timeout_milliseconds   = 10000
}

# 3. Route: POST /notes
resource "aws_apigatewayv2_route" "create_note" {
  api_id    = aws_apigatewayv2_api.notes.id
  route_key = "POST /notes"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# 4. Route: GET /notes
resource "aws_apigatewayv2_route" "list_notes" {
  api_id    = aws_apigatewayv2_api.notes.id
  route_key = "GET /notes"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# 5. Route: GET /notes/{note_id}
resource "aws_apigatewayv2_route" "get_note" {
  api_id    = aws_apigatewayv2_api.notes.id
  route_key = "GET /notes/{note_id}"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# 6. Allow API Gateway to invoke Lambda
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.notes.function_name
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_apigatewayv2_api.notes.execution_arn}/*/*"
}

# 7. Create the default stage
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.notes.id
  name        = "$default"
  auto_deploy = true

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}