output "processing_log_group_name" {
  value = aws_cloudwatch_log_group.processing.name
}

output "ml_log_group_name" {
  value = aws_cloudwatch_log_group.ml.name
}

output "api_log_group_name" {
  value = aws_cloudwatch_log_group.api.name
}

output "alarm_topic_arn" {
  value = aws_sns_topic.alarms.arn
}

output "cloudtrail_bucket_name" {
  value = "cloudtrail-bucket-placeholder"
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = aws_guardduty_detector.main.id
}

output "config_recorder_name" {
  description = "AWS Config recorder name"
  value       = aws_config_configuration_recorder.main.name
}
