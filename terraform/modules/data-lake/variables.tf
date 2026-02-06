variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "sector" {
  type = string
}

variable "kms_key_id" {
  description = "KMS key ID for S3 encryption"
  type        = string
}

variable "raw_retention_days" {
  description = "Retention period for raw data in days"
  type        = number
  default     = 730
}

variable "processed_retention_days" {
  description = "Retention period for processed data in days"
  type        = number
  default     = 365
}

variable "enable_versioning" {
  description = "Enable S3 versioning"
  type        = bool
  default     = true
}

variable "enable_access_logging" {
  description = "Enable S3 access logging"
  type        = bool
  default     = true
}
