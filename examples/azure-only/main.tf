terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

module "sentinel_connector" {
  source = "../../modules/sentinel-data-connector"

  resource_group_name      = var.resource_group_name
  location                 = var.location
  workspace_name           = var.workspace_name
  workspace_retention_days = var.workspace_retention_days
  name_suffix              = var.name_suffix
  connector_name           = var.connector_name
  create_data_connector    = var.create_data_connector
  aws_role_arn             = var.aws_role_arn
  sqs_urls                 = var.sqs_urls
  destination_table        = var.destination_table
  tags                     = var.tags
}

output "workspace_id" {
  description = "Azure resource ID of the Log Analytics workspace."
  value       = module.sentinel_connector.workspace_id
}

output "workspace_customer_id" {
  description = "Workspace GUID — use this as sentinel_workspace_id in the aws-s3-connector module."
  value       = module.sentinel_connector.workspace_customer_id
}

output "connector_id" {
  description = "Azure resource ID of the Sentinel AWS S3 data connector."
  value       = module.sentinel_connector.connector_id
}
