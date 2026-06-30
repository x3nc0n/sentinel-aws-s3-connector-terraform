terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "azurerm" {
  features {}
}

# ── AWS half ───────────────────────────────────────────────────────────────────
# The workspace GUID is required for the trust policy (ExternalId / RoleSessionName).
# On first deployment, provide sentinel_workspace_id as a known value (e.g. a
# pre-existing workspace GUID), or run the azure module first with -target:
#   terraform apply -target=module.sentinel_workspace
# then run terraform apply for everything else.

module "aws_s3_connector" {
  source = "../../modules/aws-s3-connector"

  bucket_name           = var.bucket_name
  sentinel_workspace_id = var.sentinel_workspace_id

  auth_mode                     = var.auth_mode
  sentinel_tenant_id            = var.sentinel_tenant_id
  sentinel_client_id            = var.sentinel_client_id
  partition                     = var.partition
  filter_gzip_only              = var.filter_gzip_only
  filter_prefix                 = var.filter_prefix
  enable_session_name_condition = var.enable_session_name_condition
  enable_versioning             = var.enable_versioning
  tags                          = var.tags
}

# ── Azure half ─────────────────────────────────────────────────────────────────
# AWS outputs (role ARN, SQS URL) are wired directly into the Sentinel connector.

module "sentinel_connector" {
  source = "../../modules/sentinel-data-connector"

  resource_group_name      = var.resource_group_name
  location                 = var.location
  workspace_name           = var.workspace_name
  workspace_retention_days = var.workspace_retention_days
  name_suffix              = var.name_suffix
  connector_name           = var.connector_name
  destination_table        = var.destination_table
  tags                     = var.tags

  # Wire AWS outputs directly — Terraform resolves the dependency graph
  aws_role_arn = module.aws_s3_connector.role_arn
  sqs_urls     = [module.aws_s3_connector.sqs_url]
}

# ── Outputs ────────────────────────────────────────────────────────────────────

output "role_arn" {
  description = "AWS IAM role ARN assumed by Sentinel."
  value       = module.aws_s3_connector.role_arn
}

output "sqs_url" {
  description = "SQS queue URL polled by Sentinel."
  value       = module.aws_s3_connector.sqs_url
}

output "bucket_name" {
  description = "S3 bucket name."
  value       = module.aws_s3_connector.bucket_name
}

output "workspace_id" {
  description = "Log Analytics workspace Azure resource ID."
  value       = module.sentinel_connector.workspace_id
}

output "workspace_customer_id" {
  description = "Log Analytics workspace GUID (customer ID)."
  value       = module.sentinel_connector.workspace_customer_id
}
