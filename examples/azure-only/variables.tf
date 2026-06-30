variable "resource_group_name" {
  description = "Azure resource group name."
  type        = string
}

variable "location" {
  description = "Azure region (e.g. 'eastus', 'westeurope')."
  type        = string
  default     = "eastus"
}

variable "workspace_name" {
  description = "Log Analytics workspace name."
  type        = string
}

variable "workspace_retention_days" {
  description = "Log Analytics data retention in days."
  type        = number
  default     = 90
}

variable "name_suffix" {
  description = "Optional suffix appended to resource group and workspace names to avoid naming conflicts."
  type        = string
  default     = ""
}

variable "connector_name" {
  description = "Name of the Sentinel AWS S3 data connector resource."
  type        = string
  default     = "aws-s3-connector"
}

variable "aws_role_arn" {
  description = "AWS IAM role ARN that Sentinel will assume. Obtain from the aws-s3-connector module output. Required when create_data_connector = true."
  type        = string
  default     = ""
}

variable "create_data_connector" {
  description = "Whether to create the Sentinel AWS S3 data connector. Requires a real, configured AWS OIDC role (Sentinel runs a live connectivity check). Set false to deploy only the workspace + Sentinel onboarding."
  type        = bool
  default     = true
}

variable "sqs_urls" {
  description = "SQS queue URLs for Sentinel to poll. Obtain from the aws-s3-connector module output. Required when create_data_connector = true."
  type        = list(string)
  default     = []
}

variable "destination_table" {
  description = "Sentinel destination table (e.g. 'AWSGuardDuty', 'AWSCloudTrail', 'AWSVPC')."
  type        = string
  default     = "AWSGuardDuty"
}

variable "tags" {
  description = "Tags to apply to all Azure resources."
  type        = map(string)
  default     = {}
}
