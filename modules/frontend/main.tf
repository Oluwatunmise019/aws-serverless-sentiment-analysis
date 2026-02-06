# Frontend Module - CloudFront + S3 Dashboard

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# Placeholder - Full implementation would include:
# - S3 bucket for static website hosting
# - CloudFront distribution
# - Origin Access Control (OAC)
# - WAF for IP allowlisting
# - S3 bucket policy
