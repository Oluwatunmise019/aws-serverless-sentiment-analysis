variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "sector" {
  description = "Business sector (healthcare or finance)"
  type        = string
}

variable "kms_admin_arns" {
  description = "List of IAM ARNs with KMS administrative permissions"
  type        = list(string)
  default     = []
}

variable "cloudtrail_retention_days" {
  description = "CloudTrail log retention in days"
  type        = number
  default     = 365
}

# S3 Bucket ARNs for scoped IAM policies
variable "raw_bucket_arn" {
  description = "Raw S3 bucket ARN for scoped IAM policies"
  type        = string
  default     = ""
}

variable "processed_bucket_arn" {
  description = "Processed S3 bucket ARN for scoped IAM policies"
  type        = string
  default     = ""
}

variable "curated_bucket_arn" {
  description = "Curated S3 bucket ARN for scoped IAM policies"
  type        = string
  default     = ""
}
