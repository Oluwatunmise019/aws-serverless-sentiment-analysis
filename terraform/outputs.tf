# Root Module Outputs

# Network Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.network.private_subnet_ids
}

# Data Lake Outputs
output "raw_bucket_name" {
  description = "S3 bucket name for raw data"
  value       = module.data_lake.raw_bucket_name
}

output "processed_bucket_name" {
  description = "S3 bucket name for processed data"
  value       = module.data_lake.processed_bucket_name
}

output "curated_bucket_name" {
  description = "S3 bucket name for curated data"
  value       = module.data_lake.curated_bucket_name
}

output "glue_database_name" {
  description = "Glue Catalog database name"
  value       = module.data_lake.glue_database_name
}

output "comprehend_role_arn" {
  description = "IAM role ARN for Comprehend Medical access (healthcare only)"
  value       = module.security.comprehend_role_arn
}

# Storage Outputs
output "sentiment_table_name" {
  description = "DynamoDB table name for sentiment results"
  value       = module.storage.sentiment_table_name
}

# Security Outputs
output "kms_key_ids" {
  description = "Map of KMS key IDs by service"
  value = {
    s3         = module.security.s3_kms_key_id
    dynamodb   = module.security.dynamodb_kms_key_id
    sagemaker  = module.security.sagemaker_kms_key_id
    lambda     = module.security.lambda_kms_key_id
    cloudwatch = module.security.cloudwatch_kms_key_id
  }
  sensitive = true
}

# Observability Outputs
output "alarm_topic_arn" {
  description = "SNS topic ARN for CloudWatch alarms"
  value       = module.observability.alarm_topic_arn
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.observability.guardduty_detector_id
}

output "config_recorder_name" {
  description = "AWS Config recorder name"
  value       = module.observability.config_recorder_name
}
