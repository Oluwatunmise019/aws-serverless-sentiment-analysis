output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "isolated_subnet_ids" {
  description = "Isolated subnet IDs"
  value       = aws_subnet.isolated[*].id
}

output "api_gateway_sg_id" {
  description = "API Gateway security group ID"
  value       = aws_security_group.api_gateway.id
}

output "glue_sg_id" {
  description = "Glue security group ID"
  value       = aws_security_group.glue.id
}

output "sagemaker_sg_id" {
  description = "SageMaker security group ID"
  value       = aws_security_group.sagemaker.id
}

output "api_lambda_sg_id" {
  description = "API Lambda security group ID"
  value       = aws_security_group.api_lambda.id
}

output "opensearch_sg_id" {
  description = "OpenSearch security group ID"
  value       = aws_security_group.opensearch.id
}

output "vpc_endpoints_sg_id" {
  description = "VPC endpoints security group ID"
  value       = aws_security_group.vpc_endpoints.id
}
