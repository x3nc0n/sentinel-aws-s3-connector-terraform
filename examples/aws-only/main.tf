terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "aws_s3_connector" {
  source = "../../modules/aws-s3-connector"

  bucket_name           = var.bucket_name
  sentinel_workspace_id = var.sentinel_workspace_id

  auth_mode                     = var.auth_mode
  sentinel_tenant_id            = var.sentinel_tenant_id
  sentinel_client_id            = var.sentinel_client_id
  filter_gzip_only              = var.filter_gzip_only
  filter_prefix                 = var.filter_prefix
  enable_session_name_condition = var.enable_session_name_condition
  enable_versioning             = var.enable_versioning
  tags                          = var.tags
}

output "role_arn" {
  description = "IAM role ARN — provide to the Sentinel AWS S3 data connector."
  value       = module.aws_s3_connector.role_arn
}

output "sqs_url" {
  description = "SQS queue URL — provide to the Sentinel AWS S3 data connector."
  value       = module.aws_s3_connector.sqs_url
}

output "bucket_name" {
  description = "S3 bucket name."
  value       = module.aws_s3_connector.bucket_name
}
