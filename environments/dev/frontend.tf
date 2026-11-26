
# Get the AWS account ID for a unique S3 bucket name.
data "aws_caller_identity" "current" {}

# 1. Create the frontend S3 bucket.
resource "aws_s3_bucket" "frontend" {
  bucket = "${var.project_name}-${var.environment}-frontend-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${var.project_name}-${var.environment}-frontend"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# 2. Enable static website hosting.
resource "aws_s3_bucket_website_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# 3. Allow public access to the static website files.
resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

# 4. Allow visitors to read website objects.
resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  depends_on = [
    aws_s3_bucket_public_access_block.frontend
  ]

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "PublicReadForWebsiteFiles"
        Effect    = "Allow"
        Principal = "*"

        Action = [
          "s3:GetObject"
        ]

        Resource = "${aws_s3_bucket.frontend.arn}/*"
      }
    ]
  })
}

# 5. Upload the HTML page.
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.frontend.id
  key          = "index.html"
  source       = "${path.module}/../../frontend/index.html"
  content_type = "text/html"

  etag = filemd5("${path.module}/../../frontend/index.html")
}

# 6. Upload the CSS stylesheet.
resource "aws_s3_object" "style" {
  bucket       = aws_s3_bucket.frontend.id
  key          = "style.css"
  source       = "${path.module}/../../frontend/style.css"
  content_type = "text/css"

  etag = filemd5("${path.module}/../../frontend/style.css")
}

# 7. Upload JavaScript with the real API endpoint.
resource "aws_s3_object" "app" {
  bucket = aws_s3_bucket.frontend.id
  key    = "app.js"

  content = replace(
    file("${path.module}/../../frontend/app.js"),
    "https://kxa9pubt52.execute-api.us-east-1.amazonaws.com",
    aws_apigatewayv2_api.notes.api_endpoint
  )

  content_type = "application/javascript"

  etag = md5(
    replace(
      file("${path.module}/../../frontend/app.js"),
      "https://kxa9pubt52.execute-api.us-east-1.amazonaws.com",
      aws_apigatewayv2_api.notes.api_endpoint
    )
  )
}
