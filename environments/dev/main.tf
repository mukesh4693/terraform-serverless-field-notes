
resource "aws_dynamodb_table" "notes" {
  name         = "${var.project_name}-${var.environment}-notes"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "note_id"

  attribute {
    name = "note_id"
    type = "S"
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-notes"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
