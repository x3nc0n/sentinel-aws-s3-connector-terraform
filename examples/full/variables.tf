variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "S3 bucket name for Sentinel log ingestion."
  type        = string
}

variable "sentinel_workspace_id" {
  description = <<-EOT
    Microsoft Sentinel Log Analytics workspace GUID.
    For OIDC mode with enable_session_name_condition = false, this value is only used
    structurally and may be a known or pre-existing workspace GUID.
    For legacy external_id mode, this is the ExternalId — it MUST match your workspace.
    See README.md for the bootstrap procedure on net-new deployments.
  EOT
  type        = string
}

variable "auth_mode" {
  description = "Authentication mode: 'oidc' (default) or 'external_id' (legacy)."
  type        = string
  default     = "oidc"
}

variable "sentinel_tenant_id" {
  description = "Azure AD tenant ID for Sentinel."
  type        = string
  default     = "33e01921-4d64-4f8c-a055-5bdaffd5e33d"
}

variable "sentinel_client_id" {
  description = "Azure AD application client ID for Sentinel."
  type        = string
  default     = "api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"
}

variable "partition" {
  description = "AWS ARN partition. 'arn:aws' for commercial, 'arn:aws-us-gov' for GovCloud."
  type        = string
  default     = "arn:aws"
}

variable "filter_gzip_only" {
  description = "Only notify Sentinel for .gz files."
  type        = bool
  default     = true
}

variable "filter_prefix" {
  description = "S3 key prefix filter."
  type        = string
  default     = ""
}

variable "enable_session_name_condition" {
  description = "Add sts:RoleSessionName condition to OIDC trust policy."
  type        = bool
  default     = false
}

variable "enable_versioning" {
  description = "Enable S3 bucket versioning."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Azure resource group name."
  type        = string
}

variable "location" {
  description = "Azure region."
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
  description = "Suffix for Azure resource names."
  type        = string
  default     = ""
}

variable "connector_name" {
  description = "Name of the Sentinel data connector resource."
  type        = string
  default     = "aws-s3-connector"
}

variable "destination_table" {
  description = "Sentinel destination table (e.g. 'AWSGuardDuty', 'AWSCloudTrail')."
  type        = string
  default     = "AWSGuardDuty"
}

variable "tags" {
  description = "Tags applied to all resources (both AWS and Azure)."
  type        = map(string)
  default     = {}
}
