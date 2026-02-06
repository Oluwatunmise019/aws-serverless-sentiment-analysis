# Variables for processing module (stub)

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

variable "raw_bucket_name" {
  description = "Raw data bucket name"
  type        = string
}

variable "processed_bucket_name" {
  description = "Processed data bucket name"
  type        = string
}

variable "glue_database_name" {
  description = "Glue database name"
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
}

variable "glue_role_arn" {
  description = "Glue IAM role ARN"
  type        = string
}

variable "step_functions_role_arn" {
  description = "Step Functions IAM role ARN"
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

variable "glue_sg_id" {
  description = "Glue security group ID"
  type        = string
}

variable "enable_deidentification" {
  description = "Enable de-identification for healthcare"
  type        = bool
  default     = false
}

variable "log_group_name" {
  description = "CloudWatch log group name"
  type        = string
}
