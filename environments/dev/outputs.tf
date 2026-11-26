
output "dynamodb_table_name" {
  description = "Name of the DynamoDB notes table"
  value       = aws_dynamodb_table.notes.name
}

output "dynamodb_table_arn" {
  description = "ARN of the DynamoDB notes table"
  value       = aws_dynamodb_table.notes.arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.notes.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.notes.arn
}
output "api_endpoint" {
  description = "Base URL of the HTTP API"
  value       = aws_apigatewayv2_api.notes.api_endpoint
}

output "api_id" {
  description = "ID of the HTTP API"
  value       = aws_apigatewayv2_api.notes.id
}

output "frontend_bucket_name" {
  description = "Name of the frontend S3 bucket"
  value       = aws_s3_bucket.frontend.bucket
}

output "frontend_website_url" {
  description = "S3 static website URL"
  value       = "http://${aws_s3_bucket.frontend.website_endpoint}"
}