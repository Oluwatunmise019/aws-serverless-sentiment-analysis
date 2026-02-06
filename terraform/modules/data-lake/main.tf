# Data Lake Module - S3 Buckets, Glue Catalog, Lake Formation

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# S3 Buckets for Data Lake (Raw, Processed, Curated)

# Raw Bucket
resource "aws_s3_bucket" "raw" {
  bucket = "${local.name_prefix}-raw-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${local.name_prefix}-raw"
    DataTier    = "raw"
    Sensitivity = var.sector == "healthcare" ? "PHI" : "Confidential"
  }
}

resource "aws_s3_bucket_versioning" "raw" {
  bucket = aws_s3_bucket.raw.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "raw" {
  bucket = aws_s3_bucket.raw.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_id
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "raw" {
  bucket = aws_s3_bucket.raw.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "raw" {
  bucket = aws_s3_bucket.raw.id

  rule {
    id     = "archive-old-data"
    status = "Enabled"

    transition {
      days          = 90
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 180
      storage_class = "GLACIER"
    }

    expiration {
      days = var.raw_retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

resource "aws_s3_bucket_logging" "raw" {
  count  = var.enable_access_logging ? 1 : 0
  bucket = aws_s3_bucket.raw.id

  target_bucket = aws_s3_bucket.access_logs[0].id
  target_prefix = "raw-access-logs/"
}

resource "aws_s3_bucket_policy" "raw" {
  bucket = aws_s3_bucket.raw.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.raw.arn,
          "${aws_s3_bucket.raw.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

# Processed Bucket
resource "aws_s3_bucket" "processed" {
  bucket = "${local.name_prefix}-processed-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${local.name_prefix}-processed"
    DataTier    = "processed"
    Sensitivity = var.sector == "healthcare" ? "PHI" : "Confidential"
  }
}

resource "aws_s3_bucket_versioning" "processed" {
  bucket = aws_s3_bucket.processed.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "processed" {
  bucket = aws_s3_bucket.processed.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_id
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "processed" {
  bucket = aws_s3_bucket.processed.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "processed" {
  bucket = aws_s3_bucket.processed.id

  rule {
    id     = "archive-processed-data"
    status = "Enabled"

    transition {
      days          = 60
      storage_class = "STANDARD_IA"
    }

    expiration {
      days = var.processed_retention_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

resource "aws_s3_bucket_policy" "processed" {
  bucket = aws_s3_bucket.processed.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.processed.arn,
          "${aws_s3_bucket.processed.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

# Curated Bucket (analytics-ready)
resource "aws_s3_bucket" "curated" {
  bucket = "${local.name_prefix}-curated-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name        = "${local.name_prefix}-curated"
    DataTier    = "curated"
    Sensitivity = var.sector == "healthcare" ? "De-identified" : "Internal"
  }
}

resource "aws_s3_bucket_versioning" "curated" {
  bucket = aws_s3_bucket.curated.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "curated" {
  bucket = aws_s3_bucket.curated.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_id
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "curated" {
  bucket = aws_s3_bucket.curated.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "curated" {
  bucket = aws_s3_bucket.curated.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.curated.arn,
          "${aws_s3_bucket.curated.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

# Access Logs Bucket (optional)
resource "aws_s3_bucket" "access_logs" {
  count  = var.enable_access_logging ? 1 : 0
  bucket = "${local.name_prefix}-access-logs-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "${local.name_prefix}-access-logs"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "access_logs" {
  count  = var.enable_access_logging ? 1 : 0
  bucket = aws_s3_bucket.access_logs[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_id
    }
  }
}

resource "aws_s3_bucket_public_access_block" "access_logs" {
  count  = var.enable_access_logging ? 1 : 0
  bucket = aws_s3_bucket.access_logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Glue Data Catalog

resource "aws_glue_catalog_database" "main" {
  name        = "${local.name_prefix}_sentiment_db"
  description = "Glue catalog for sentiment analysis pipeline"

  tags = {
    Name = "${local.name_prefix}-glue-db"
  }
}

# Raw Data Table
resource "aws_glue_catalog_table" "raw_text" {
  name          = "raw_text_data"
  database_name = aws_glue_catalog_database.main.name

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.raw.bucket}/"
    input_format  = "org.apache.hadoop.mapred.TextInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
    }

    columns {
      name = "text_id"
      type = "string"
    }

    columns {
      name = "text_content"
      type = "string"
    }

    columns {
      name = "source"
      type = "string"
    }

    columns {
      name = "timestamp"
      type = "timestamp"
    }
  }
}

# Processed Data Table
resource "aws_glue_catalog_table" "processed_text" {
  name          = "processed_text_data"
  database_name = aws_glue_catalog_database.main.name

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.processed.bucket}/"
    input_format  = "org.apache.hadoop.mapred.SequenceFileInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveSequenceFileOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"

      parameters = {
        "serialization.format" = "1"
      }
    }

    columns {
      name = "text_id"
      type = "string"
    }

    columns {
      name = "cleaned_text"
      type = "string"
    }

    columns {
      name = "tokens"
      type = "array<string>"
    }

    columns {
      name = "processed_timestamp"
      type = "timestamp"
    }
  }
}

# Curated Sentiment Results Table
resource "aws_glue_catalog_table" "sentiment_results" {
  name          = "sentiment_results"
  database_name = aws_glue_catalog_database.main.name

  storage_descriptor {
    location      = "s3://${aws_s3_bucket.curated.bucket}/sentiment/"
    input_format  = "org.apache.hadoop.mapred.SequenceFileInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.HiveSequenceFileOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe"
    }

    columns {
      name = "text_id"
      type = "string"
    }

    columns {
      name = "sentiment"
      type = "string"
    }

    columns {
      name = "confidence_positive"
      type = "double"
    }

    columns {
      name = "confidence_negative"
      type = "double"
    }

    columns {
      name = "confidence_neutral"
      type = "double"
    }

    columns {
      name = "entities"
      type = "array<string>"
    }

    columns {
      name = "inference_timestamp"
      type = "timestamp"
    }
  }

  partition_keys {
    name = "year"
    type = "string"
  }

  partition_keys {
    name = "month"
    type = "string"
  }

  partition_keys {
    name = "day"
    type = "string"
  }
}

data "aws_caller_identity" "current" {}
