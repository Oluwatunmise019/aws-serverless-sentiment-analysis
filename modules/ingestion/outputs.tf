output "api_endpoint" {
  value = ""
}

output "kinesis_stream_name" {
  value = var.enable_streaming ? "kinesis-stream-placeholder" : ""
}
