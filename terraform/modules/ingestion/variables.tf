# Variables for ingestion module (stub)

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "sector" {
  description = "Sector (healthcare or finance)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs"
  type        = list(string)
}

variable "api_gateway_sg_id" {
  description = "API Gateway security group ID"
  type        = string
}

variable "raw_bucket_name" {
  description = "Raw data bucket name"
  type        = string
}

variable "raw_bucket_arn" {
  description = "Raw data bucket ARN"
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
}

variable "ingestion_role_arn" {
  description = "Ingestion IAM role ARN"
  type        = string
}

variable "enable_streaming" {
  description = "Enable Kinesis streaming for real-time ingestion"
  type        = bool
  default     = false
}

variable "enable_waf" {
  description = "Enable WAF for API Gateway"
  type        = bool
  default     = false
}

variable "enable_batch_only" {
  description = "Enable batch-only ingestion (no streaming)"
  type        = bool
  default     = false
}
