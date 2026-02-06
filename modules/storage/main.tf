# Storage Module - DynamoDB, OpenSearch

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# DynamoDB Table for Sentiment Results
resource "aws_dynamodb_table" "sentiment_results" {
  name         = "${local.name_prefix}-sentiment-results"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "text_id"
  range_key    = "timestamp"

  attribute {
    name = "text_id"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "N"
  }

  attribute {
    name = "source"
    type = "S"
  }

  global_secondary_index {
    name            = "source-timestamp-index"
    hash_key        = "source"
    range_key       = "timestamp"
    projection_type = "ALL"
  }

  point_in_time_recovery {
    enabled = var.enable_point_in_time_recovery
  }

  deletion_protection_enabled = var.enable_deletion_protection

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }

  tags = {
    Name = "${local.name_prefix}-sentiment-results"
  }
}

# Placeholder for OpenSearch (finance only)
# Full implementation would include:
# - aws_opensearch_domain
# - Access policies
# - VPC configuration
# - Encryption settings
