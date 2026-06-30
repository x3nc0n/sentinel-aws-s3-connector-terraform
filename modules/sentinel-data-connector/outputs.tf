output "resource_group_id" {
  description = "Resource ID of the Azure resource group."
  value       = azurerm_resource_group.this.id
}

output "workspace_id" {
  description = "Azure resource ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_customer_id" {
  description = "Log Analytics workspace customer (GUID) ID. Use this as sentinel_workspace_id in the aws-s3-connector module."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

output "connector_id" {
  description = "Azure resource ID of the Sentinel AWS S3 data connector (null when create_data_connector = false)."
  value       = var.create_data_connector ? azurerm_sentinel_data_connector_aws_s3.this[0].id : null
}
