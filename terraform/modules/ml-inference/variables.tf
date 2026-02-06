# Variables for ml-inference module (stub)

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

variable "sagemaker_sg_id" {
  description = "SageMaker security group ID"
  type        = string
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
}

variable "sagemaker_role_arn" {
  description = "SageMaker IAM role ARN"
  type        = string
}

variable "processed_bucket_name" {
  description = "Processed data bucket name"
  type        = string
}

variable "curated_bucket_name" {
  description = "Curated data bucket name"
  type        = string
}

variable "use_comprehend_medical" {
  description = "Use Amazon Comprehend Medical for healthcare"
  type        = bool
  default     = false
}

variable "deploy_custom_endpoint" {
  description = "Deploy custom SageMaker endpoint"
  type        = bool
  default     = false
}

variable "sagemaker_instance_type" {
  description = "SageMaker instance type"
  type        = string
  default     = "ml.m5.xlarge"
}

variable "enable_model_monitoring" {
  description = "Enable SageMaker Model Monitor"
  type        = bool
  default     = false
}

variable "log_group_name" {
  description = "CloudWatch log group name"
  type        = string
}
