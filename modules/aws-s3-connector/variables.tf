variable "bucket_name" {
  description = "Name of the S3 bucket to create and configure for Sentinel log ingestion."
  type        = string
}

variable "auth_mode" {
  description = "Authentication model: 'oidc' (modern OIDC web-identity federation, default) or 'external_id' (legacy cross-account with ExternalId)."
  type        = string
  default     = "oidc"

  validation {
    condition     = contains(["oidc", "external_id"], var.auth_mode)
    error_message = "auth_mode must be 'oidc' or 'external_id'."
  }
}

variable "sentinel_tenant_id" {
  description = "Azure AD tenant ID for Microsoft Sentinel. Commercial-cloud default is pre-populated."
  type        = string
  default     = "33e01921-4d64-4f8c-a055-5bdaffd5e33d"
}

variable "sentinel_client_id" {
  description = "Azure AD application client ID for Microsoft Sentinel. Commercial-cloud default is pre-populated."
  type        = string
  default     = "api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"
}

variable "sentinel_workspace_id" {
  description = "Microsoft Sentinel Log Analytics workspace (customer) ID. Required as ExternalId in 'external_id' mode; optionally used as RoleSessionName suffix in 'oidc' mode when enable_session_name_condition = true."
  type        = string
}

variable "sentinel_aws_account_id" {
  description = "AWS account ID owned by Microsoft Sentinel. Used only in 'external_id' mode trust policy. Commercial-cloud default is pre-populated."
  type        = string
  default     = "197857026523"
}

variable "partition" {
  description = "AWS ARN partition prefix. Use 'arn:aws' for commercial cloud (default) or 'arn:aws-us-gov' for GovCloud."
  type        = string
  default     = "arn:aws"

  validation {
    condition     = contains(["arn:aws", "arn:aws-us-gov", "arn:aws-cn"], var.partition)
    error_message = "partition must be 'arn:aws', 'arn:aws-us-gov', or 'arn:aws-cn'."
  }
}

variable "iam_role_name" {
  description = "Override the IAM role name. Defaults to 'OIDC_Sentinel-<bucket_name>' when null."
  type        = string
  default     = null
}

variable "sqs_queue_prefix" {
  description = "Prefix for the SQS queue name. Full queue name will be '<prefix>-<bucket_name>'."
  type        = string
  default     = "AzureSentinelNotifications"
}

variable "filter_prefix" {
  description = "S3 key prefix filter for bucket notifications forwarded to SQS. Empty string means no prefix filter."
  type        = string
  default     = ""
}

variable "filter_gzip_only" {
  description = "When true (default), adds a '.gz' suffix filter to the S3 bucket notification, limiting events to compressed log files."
  type        = bool
  default     = true
}

variable "enable_session_name_condition" {
  description = "OIDC mode only. When true, adds a 'sts:RoleSessionName = MicrosoftSentinel_<workspace_id>' condition to the assume-role trust policy. Provides additional session auditing. Default false."
  type        = bool
  default     = false
}

variable "create_oidc_provider" {
  description = "Whether to create the IAM OIDC identity provider for sts.windows.net. Set to false if the provider already exists in the AWS account (only one per tenant URL is allowed)."
  type        = bool
  default     = true
}

variable "enable_versioning" {
  description = "Enable S3 bucket versioning. Useful for audit trails. Default false."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Map of tags to apply to all AWS resources created by this module."
  type        = map(string)
  default     = {}
}
