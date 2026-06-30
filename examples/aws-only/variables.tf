variable "aws_region" {
  description = "AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "S3 bucket name for Sentinel log ingestion."
  type        = string
}

variable "sentinel_workspace_id" {
  description = "Microsoft Sentinel Log Analytics workspace GUID. Used as ExternalId (legacy mode) or optional RoleSessionName suffix (OIDC mode)."
  type        = string
}

variable "auth_mode" {
  description = "Authentication mode: 'oidc' (default) or 'external_id' (legacy)."
  type        = string
  default     = "oidc"
}

variable "sentinel_tenant_id" {
  description = "Azure AD tenant ID for Sentinel. Leave as default for commercial cloud."
  type        = string
  default     = "33e01921-4d64-4f8c-a055-5bdaffd5e33d"
}

variable "sentinel_client_id" {
  description = "Azure AD application client ID for Sentinel. Leave as default for commercial cloud."
  type        = string
  default     = "api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"
}

variable "filter_gzip_only" {
  description = "Only notify Sentinel for .gz files."
  type        = bool
  default     = true
}

variable "filter_prefix" {
  description = "S3 key prefix filter for notifications."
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

variable "tags" {
  description = "Tags to apply to all AWS resources."
  type        = map(string)
  default     = {}
}
