output "role_arn" {
  description = "ARN of the IAM role that Microsoft Sentinel assumes to read S3 and SQS."
  value       = aws_iam_role.sentinel.arn
}

output "sqs_url" {
  description = "URL of the SQS queue that receives S3 event notifications. Used as sqs_urls input to the sentinel-data-connector module."
  value       = aws_sqs_queue.this.url
}

output "sqs_arn" {
  description = "ARN of the SQS queue."
  value       = aws_sqs_queue.this.arn
}

output "bucket_name" {
  description = "Name of the S3 bucket created for Sentinel log ingestion."
  value       = aws_s3_bucket.this.id
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC identity provider (null when auth_mode = 'external_id' or create_oidc_provider = false)."
  value       = length(aws_iam_openid_connect_provider.sentinel) > 0 ? aws_iam_openid_connect_provider.sentinel[0].arn : null
}
