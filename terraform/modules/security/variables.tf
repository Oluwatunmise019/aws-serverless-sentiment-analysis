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
