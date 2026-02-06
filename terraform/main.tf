# Root Module - Sentiment Analysis Pipeline
# Supports both Healthcare and Financial sectors

terraform {
  required_version = ">= 1.13"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.31"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "SentimentAnalysisPipeline"
      Sector      = var.sector
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Network Layer
module "network" {
  source = "./modules/network"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  sector             = var.sector
}

# Security Layer (IAM, KMS, Secrets)
module "security" {
  source = "./modules/security"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # KMS key policies
  kms_admin_arns = var.kms_admin_arns

  # Audit retention
  cloudtrail_retention_days = var.sector == "healthcare" ? 2555 : 365 # 7 years for HIPAA
}

# Data Lake (S3 + Glue Catalog)
module "data_lake" {
  source = "./modules/data-lake"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Encryption
  kms_key_id = module.security.s3_kms_key_id

  # Lifecycle policies
  raw_retention_days       = var.sector == "healthcare" ? 2555 : 730
  processed_retention_days = var.sector == "healthcare" ? 2555 : 365

  # Versioning required for both sectors
  enable_versioning = true

  # Access logging
  enable_access_logging = true
}

# Ingestion Layer
module "ingestion" {
  source = "./modules/ingestion"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Network
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  api_gateway_sg_id  = module.network.api_gateway_sg_id

  # Storage
  raw_bucket_name = module.data_lake.raw_bucket_name
  raw_bucket_arn  = module.data_lake.raw_bucket_arn

  # Security
  kms_key_id         = module.security.s3_kms_key_id
  ingestion_role_arn = module.security.ingestion_role_arn

  # Finance-specific: enable streaming + WAF
  enable_streaming = var.sector == "finance" ? true : false
  enable_waf       = var.sector == "finance" ? true : false

  # Healthcare-specific: enable batch only
  enable_batch_only = var.sector == "healthcare" ? true : false
}

# Processing Layer (Glue, Step Functions)
module "processing" {
  source = "./modules/processing"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Storage
  raw_bucket_name       = module.data_lake.raw_bucket_name
  processed_bucket_name = module.data_lake.processed_bucket_name
  glue_database_name    = module.data_lake.glue_database_name

  # Security
  kms_key_id              = module.security.s3_kms_key_id
  glue_role_arn           = module.security.glue_role_arn
  step_functions_role_arn = module.security.step_functions_role_arn

  # Network (for Glue jobs in VPC)
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  glue_sg_id         = module.network.glue_sg_id

  # Healthcare: enable de-identification
  enable_deidentification = var.sector == "healthcare" ? true : false

  # Observability
  log_group_name = module.observability.processing_log_group_name
}

# ML Inference Layer
module "ml_inference" {
  source = "./modules/ml-inference"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Network
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  sagemaker_sg_id    = module.network.sagemaker_sg_id

  # Security
  kms_key_id         = module.security.sagemaker_kms_key_id
  sagemaker_role_arn = module.security.sagemaker_role_arn

  # Storage
  processed_bucket_name = module.data_lake.processed_bucket_name
  curated_bucket_name   = module.data_lake.curated_bucket_name

  # Healthcare: use Comprehend Medical (managed)
  use_comprehend_medical = var.sector == "healthcare" ? true : false

  # Finance: deploy custom SageMaker endpoint
  deploy_custom_endpoint  = var.sector == "finance" ? true : false
  sagemaker_instance_type = var.sagemaker_instance_type

  # Finance: enable model monitoring
  enable_model_monitoring = var.sector == "finance" ? true : false

  # Observability
  log_group_name = module.observability.ml_log_group_name
}

# Results Storage (DynamoDB, optional OpenSearch)
module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Security
  kms_key_arn = module.security.dynamodb_kms_key_arn

  # DynamoDB configuration
  enable_point_in_time_recovery = true
  enable_deletion_protection    = var.environment == "prod" ? true : false

  # Finance: optional OpenSearch for analytics
  enable_opensearch = var.sector == "finance" ? var.enable_opensearch : false

  # Network (for OpenSearch)
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  opensearch_sg_id   = module.network.opensearch_sg_id
}

# API Layer (Results access)
module "api" {
  source = "./modules/api"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Network
  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids
  api_lambda_sg_id   = module.network.api_lambda_sg_id

  # Storage
  dynamodb_table_name = module.storage.sentiment_table_name
  dynamodb_table_arn  = module.storage.sentiment_table_arn

  # Security
  kms_key_id          = module.security.lambda_kms_key_id
  api_lambda_role_arn = module.security.api_lambda_role_arn

  # Finance: enable WAF + rate limiting
  enable_waf = var.sector == "finance" ? true : false

  # Healthcare: stricter access controls
  require_api_key = var.sector == "healthcare" ? true : false
  enable_vpc_link = true

  # Observability
  log_group_name = module.observability.api_log_group_name
}

# Observability Layer (CloudWatch, CloudTrail, Config)
module "observability" {
  source = "./modules/observability"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector

  # Log retention
  log_retention_days = var.sector == "healthcare" ? 2555 : 365

  # Alarms
  alarm_email = var.alarm_email

  # Healthcare: enable Macie for PHI detection
  enable_macie = var.sector == "healthcare" ? true : false

  # S3 buckets to monitor
  data_lake_bucket_names = [
    module.data_lake.raw_bucket_name,
    module.data_lake.processed_bucket_name,
    module.data_lake.curated_bucket_name
  ]

  # Security
  kms_key_id          = module.security.cloudwatch_kms_key_id
  cloudtrail_role_arn = module.security.cloudtrail_role_arn
  config_role_arn     = module.security.config_role_arn
  config_bucket_name  = module.security.config_bucket_name
}

# Frontend (CloudFront + S3 Dashboard)
module "frontend" {
  source = "./modules/frontend"

  project_name = var.project_name
  environment  = var.environment
  sector       = var.sector
}
