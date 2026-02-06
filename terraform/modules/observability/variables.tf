variable "project_name" { type = string }
variable "environment" { type = string }
variable "sector" { type = string }
variable "log_retention_days" { type = number }
variable "alarm_email" { type = string }
variable "enable_macie" { type = bool }
variable "data_lake_bucket_names" { type = list(string) }
variable "kms_key_id" { type = string }
variable "cloudtrail_role_arn" { type = string }
variable "config_role_arn" {
  description = "IAM role ARN for AWS Config"
  type        = string
}
variable "config_bucket_name" {
  description = "S3 bucket name for AWS Config delivery"
  type        = string
}
