# sentinel-data-connector Module

Creates the Azure-side resources for the Microsoft Sentinel AWS S3 data connector.

## What this module creates

| Resource | Purpose |
|---|---|
| `azurerm_resource_group` | Container for Sentinel resources |
| `azurerm_log_analytics_workspace` | Log Analytics workspace (PerGB2018) |
| `azurerm_sentinel_log_analytics_workspace_onboarding` | Enables Microsoft Sentinel on the workspace |
| `azurerm_sentinel_data_connector_aws_s3` | Configures Sentinel to poll SQS and ingest from S3 |

## Usage

```hcl
module "sentinel_connector" {
  source = "../../modules/sentinel-data-connector"

  resource_group_name = "rg-sentinel-aws"
  workspace_name      = "law-sentinel-prod"
  aws_role_arn        = "arn:aws:iam::123456789012:role/OIDC_Sentinel-my-logs"
  sqs_urls            = ["https://sqs.us-east-1.amazonaws.com/123456789012/AzureSentinelNotifications-my-logs"]
  destination_table   = "AWSGuardDuty"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `resource_group_name` | Azure resource group name | `string` | — | yes |
| `workspace_name` | Log Analytics workspace name | `string` | — | yes |
| `aws_role_arn` | AWS IAM role ARN for Sentinel to assume | `string` | — | yes |
| `sqs_urls` | SQS queue URLs to poll | `list(string)` | — | yes |
| `location` | Azure region | `string` | `"eastus"` | no |
| `workspace_sku` | Workspace SKU | `string` | `"PerGB2018"` | no |
| `workspace_retention_days` | Retention days (30–730) | `number` | `90` | no |
| `connector_name` | Data connector resource name | `string` | `"aws-s3-connector"` | no |
| `destination_table` | Sentinel log table | `string` | `"AWSGuardDuty"` | no |
| `name_suffix` | Resource name suffix | `string` | `""` | no |
| `tags` | Azure resource tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `workspace_id` | Azure resource ID of the workspace |
| `workspace_customer_id` | Workspace GUID — use as `sentinel_workspace_id` in the AWS module |
| `resource_group_id` | Azure resource ID of the resource group |
| `connector_id` | Azure resource ID of the data connector |

## Supported destination tables

Common values for `destination_table`:

| Value | Log type |
|---|---|
| `AWSGuardDuty` | Amazon GuardDuty findings |
| `AWSCloudTrail` | AWS CloudTrail management/data events |
| `AWSVPC` | VPC Flow Logs |

Refer to [Sentinel AWS S3 connector docs](https://learn.microsoft.com/azure/sentinel/connect-aws-s3) for the full list.
