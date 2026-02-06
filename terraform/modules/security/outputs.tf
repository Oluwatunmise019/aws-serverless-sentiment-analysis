output "s3_kms_key_id" {
  description = "S3 KMS key ID"
  value       = aws_kms_key.s3.id
}

output "s3_kms_key_arn" {
  description = "S3 KMS key ARN"
  value       = aws_kms_key.s3.arn
}

output "dynamodb_kms_key_id" {
  description = "DynamoDB KMS key ID"
  value       = aws_kms_key.dynamodb.id
}

output "dynamodb_kms_key_arn" {
  description = "DynamoDB KMS key ARN"
  value       = aws_kms_key.dynamodb.arn
}

output "sagemaker_kms_key_id" {
  description = "SageMaker KMS key ID"
  value       = aws_kms_key.sagemaker.id
}

output "sagemaker_kms_key_arn" {
  description = "SageMaker KMS key ARN"
  value       = aws_kms_key.sagemaker.arn
}

output "lambda_kms_key_id" {
  description = "Lambda KMS key ID"
  value       = aws_kms_key.lambda.id
}

output "lambda_kms_key_arn" {
  description = "Lambda KMS key ARN"
  value       = aws_kms_key.lambda.arn
}

output "cloudwatch_kms_key_id" {
  description = "CloudWatch KMS key ID"
  value       = aws_kms_key.cloudwatch.id
}

output "cloudwatch_kms_key_arn" {
  description = "CloudWatch KMS key ARN"
  value       = aws_kms_key.cloudwatch.arn
}

output "ingestion_role_arn" {
  description = "Ingestion Lambda IAM role ARN"
  value       = aws_iam_role.ingestion.arn
}

output "glue_role_arn" {
  description = "Glue ETL IAM role ARN"
  value       = aws_iam_role.glue.arn
}

output "step_functions_role_arn" {
  description = "Step Functions IAM role ARN"
  value       = aws_iam_role.step_functions.arn
}

output "sagemaker_role_arn" {
  description = "SageMaker IAM role ARN"
  value       = aws_iam_role.sagemaker.arn
}

output "api_lambda_role_arn" {
  description = "API Lambda IAM role ARN"
  value       = aws_iam_role.api_lambda.arn
}

output "cloudtrail_role_arn" {
  description = "CloudTrail IAM role ARN"
  value       = aws_iam_role.cloudtrail.arn
}

output "comprehend_role_arn" {
  description = "Comprehend IAM role ARN"
  value       = aws_iam_role.comprehend.arn
}

output "config_role_arn" {
  description = "AWS Config IAM role ARN"
  value       = aws_iam_role.config.arn
}

output "config_bucket_name" {
  description = "AWS Config S3 bucket name"
  value       = aws_s3_bucket.config.id
}
