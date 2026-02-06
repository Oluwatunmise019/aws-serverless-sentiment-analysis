output "sagemaker_endpoint_name" {
  value = var.deploy_custom_endpoint ? "sagemaker-endpoint-placeholder" : ""
}
