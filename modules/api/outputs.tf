output "api_endpoint" {
  value = "https://api-placeholder.execute-api.us-east-1.amazonaws.com"
}

output "api_key" {
  value     = var.require_api_key ? "api-key-placeholder" : ""
  sensitive = true
}
