locals {
  suffix         = var.name_suffix != "" ? "-${var.name_suffix}" : ""
  rg_name        = "${var.resource_group_name}${local.suffix}"
  workspace_name = "${var.workspace_name}${local.suffix}"
}

resource "azurerm_resource_group" "this" {
  name     = local.rg_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = local.workspace_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = var.workspace_sku
  retention_in_days   = var.workspace_retention_days
  tags                = var.tags
}

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  workspace_id = azurerm_log_analytics_workspace.this.id
}

# NOTE: On create, Microsoft Sentinel performs a LIVE connectivity check — it
# attempts sts:AssumeRoleWithWebIdentity against aws_role_arn. The AWS-side OIDC
# provider and IAM role (see modules/aws-s3-connector) MUST already exist and
# trust this workspace, or creation fails with "Connectivity check failed"
# (S3B40029). Set create_data_connector = false to deploy only the workspace +
# Sentinel onboarding (e.g. when the AWS side is provisioned separately/later).
resource "azurerm_sentinel_data_connector_aws_s3" "this" {
  count = var.create_data_connector ? 1 : 0

  name                       = var.connector_name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  aws_role_arn               = var.aws_role_arn
  sqs_urls                   = var.sqs_urls
  destination_table          = var.destination_table

  depends_on = [azurerm_sentinel_log_analytics_workspace_onboarding.this]
}
