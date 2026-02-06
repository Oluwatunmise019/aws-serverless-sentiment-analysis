# Root Module Variables

variable "project_name" {
  description = "Project name, used for resource naming"
  type        = string
  default     = "sentiment-analysis"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod"
  }
}

variable "sector" {
  description = "Business sector (healthcare or finance) - drives compliance and architecture decisions"
  type        = string

  validation {
    condition     = contains(["healthcare", "finance"], var.sector)
    error_message = "Sector must be healthcare or finance"
  }
}

variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

# Network Configuration
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones for multi-AZ deployment"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

# Security Configuration
variable "kms_admin_arns" {
  description = "List of IAM ARNs with KMS key administrative permissions"
  type        = list(string)
  default     = []
}

variable "alarm_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
}

variable "dashboard_allowed_ips" {
  description = "List of CIDR blocks allowed to access the dashboard"
  type        = list(string)
  default     = []
}

# ML Configuration
variable "sagemaker_instance_type" {
  description = "SageMaker endpoint instance type (finance only)"
  type        = string
  default     = "ml.m5.xlarge"
}

variable "enable_opensearch" {
  description = "Enable OpenSearch for analytics (finance only)"
  type        = bool
  default     = false
}

# Tagging
variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}
