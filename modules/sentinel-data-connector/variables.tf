variable "resource_group_name" {
  description = "Name of the Azure resource group to create."
  type        = string
}

variable "location" {
  description = "Azure region for all resources (e.g. 'eastus', 'westeurope')."
  type        = string
  default     = "eastus"
}

variable "workspace_name" {
  description = "Name of the Log Analytics workspace."
  type        = string
}

variable "workspace_sku" {
  description = "Pricing SKU for the Log Analytics workspace."
  type        = string
  default     = "PerGB2018"
}

variable "workspace_retention_days" {
  description = "Data retention period in days for the Log Analytics workspace (30–730)."
  type        = number
  default     = 90
}

variable "connector_name" {
  description = "Name of the Sentinel AWS S3 data connector resource."
  type        = string
  default     = "aws-s3-connector"
}

variable "create_data_connector" {
  description = "Whether to create the Sentinel AWS S3 data connector. When true, Sentinel runs a live connectivity check that requires a real, correctly-configured AWS OIDC role at aws_role_arn. Set false to deploy only the workspace + Sentinel onboarding (AWS side provisioned separately)."
  type        = bool
  default     = true
}

variable "aws_role_arn" {
  description = "ARN of the AWS IAM role that Microsoft Sentinel will assume to read from S3/SQS. Required when create_data_connector = true."
  type        = string
  default     = ""
}

variable "sqs_urls" {
  description = "List of SQS queue URLs for Sentinel to poll for S3 event notifications. Required when create_data_connector = true."
  type        = list(string)
  default     = []
}

variable "destination_table" {
  description = "Sentinel destination table for ingested AWS log data (e.g. 'AWSGuardDuty', 'AWSCloudTrail', 'AWSVPC')."
  type        = string
  default     = "AWSGuardDuty"
}

variable "name_suffix" {
  description = "Optional suffix appended to resource names (resource group, workspace) to avoid naming conflicts across environments."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Map of tags to apply to Azure resources."
  type        = map(string)
  default     = {}
}
