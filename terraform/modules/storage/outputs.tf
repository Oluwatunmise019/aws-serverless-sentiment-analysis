output "sentiment_table_name" {
  value = aws_dynamodb_table.sentiment_results.name
}

output "sentiment_table_arn" {
  value = aws_dynamodb_table.sentiment_results.arn
}

output "opensearch_endpoint" {
  value = var.enable_opensearch ? "opensearch-placeholder.us-east-1.es.amazonaws.com" : ""
}
