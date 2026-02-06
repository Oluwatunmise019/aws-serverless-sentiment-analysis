output "raw_bucket_name" {
  value = aws_s3_bucket.raw.id
}

output "raw_bucket_arn" {
  value = aws_s3_bucket.raw.arn
}

output "processed_bucket_name" {
  value = aws_s3_bucket.processed.id
}

output "processed_bucket_arn" {
  value = aws_s3_bucket.processed.arn
}

output "curated_bucket_name" {
  value = aws_s3_bucket.curated.id
}

output "curated_bucket_arn" {
  value = aws_s3_bucket.curated.arn
}

output "glue_database_name" {
  value = aws_glue_catalog_database.main.name
}
