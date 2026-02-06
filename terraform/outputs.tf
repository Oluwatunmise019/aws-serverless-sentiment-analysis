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

# Ingestion Outputs
output "ingestion_api_endpoint" {
  description = "API Gateway endpoint for data ingestion"
  value       = module.ingestion.api_endpoint
}

output "kinesis_stream_name" {
  description = "Kinesis stream name (finance only)"
  value       = module.ingestion.kinesis_stream_name
}

# Processing Outputs
output "step_function_arn" {
  description = "Step Functions state machine ARN for orchestration"
  value       = module.processing.step_function_arn
}

output "glue_job_names" {
  description = "List of Glue job names"
  value       = module.processing.glue_job_names
}

# ML Inference Outputs
output "sagemaker_endpoint_name" {
  description = "SageMaker endpoint name (finance only)"
  value       = module.ml_inference.sagemaker_endpoint_name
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

output "opensearch_endpoint" {
  description = "OpenSearch domain endpoint (finance only, if enabled)"
  value       = module.storage.opensearch_endpoint
}

# API Outputs
output "results_api_endpoint" {
  description = "API Gateway endpoint for querying sentiment results"
  value       = module.api.api_endpoint
}

output "api_key" {
  description = "API key for results API (healthcare only)"
  value       = module.api.api_key
  sensitive   = true
}

# Frontend Outputs
output "dashboard_url" {
  description = "CloudFront URL for sentiment dashboard"
  value       = module.frontend.cloudfront_url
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
output "cloudtrail_bucket_name" {
  description = "S3 bucket name for CloudTrail logs"
  value       = module.observability.cloudtrail_bucket_name
}

output "alarm_topic_arn" {
  description = "SNS topic ARN for CloudWatch alarms"
  value       = module.observability.alarm_topic_arn
}
