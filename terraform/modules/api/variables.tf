# Variables for api module (stub)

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

variable "api_lambda_sg_id" {
  description = "API Lambda security group ID"
  type        = string
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name"
  type        = string
}

variable "dynamodb_table_arn" {
  description = "DynamoDB table ARN"
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
}

variable "api_lambda_role_arn" {
  description = "API Lambda IAM role ARN"
  type        = string
}

variable "enable_waf" {
  description = "Enable WAF for API Gateway"
  type        = bool
  default     = false
}

variable "require_api_key" {
  description = "Require API key for authentication"
  type        = bool
  default     = false
}

variable "enable_vpc_link" {
  description = "Enable VPC link for API Gateway"
  type        = bool
  default     = true
}

variable "log_group_name" {
  description = "CloudWatch log group name"
  type        = string
}
