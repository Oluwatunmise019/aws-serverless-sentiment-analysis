# Observability Module - CloudWatch, CloudTrail, Config, Macie

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "processing" {
  name              = "/aws/processing/${local.name_prefix}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_id

  tags = {
    Name = "${local.name_prefix}-processing-logs"
  }
}

resource "aws_cloudwatch_log_group" "ml" {
  name              = "/aws/ml/${local.name_prefix}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_id

  tags = {
    Name = "${local.name_prefix}-ml-logs"
  }
}

resource "aws_cloudwatch_log_group" "api" {
  name              = "/aws/api/${local.name_prefix}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_id

  tags = {
    Name = "${local.name_prefix}-api-logs"
  }
}

# SNS Topic for Alarms
resource "aws_sns_topic" "alarms" {
  name              = "${local.name_prefix}-alarms"
  kms_master_key_id = var.kms_key_id

  tags = {
    Name = "${local.name_prefix}-alarms"
  }
}

resource "aws_sns_topic_subscription" "alarm_email" {
  count     = var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Placeholder for CloudTrail, Config, Macie
# Full implementation would include:
# - aws_cloudtrail with S3 data events
# - aws_s3_bucket for CloudTrail logs
# - aws_config_configuration_recorder
# - aws_config_delivery_channel
# - aws_macie2_classification_job (healthcare)
