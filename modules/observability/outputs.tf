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
