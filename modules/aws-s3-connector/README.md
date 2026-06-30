# aws-s3-connector Module

Creates and wires together all AWS-side resources needed for the Microsoft Sentinel AWS S3 data connector.

## What this module creates

| Resource | Purpose |
|---|---|
| `aws_s3_bucket` | Log source bucket (with public-access block) |
| `aws_s3_bucket_versioning` | Optional versioning |
| `aws_iam_openid_connect_provider` | OIDC provider for `sts.windows.net/<tenant>/` (OIDC mode only) |
| `aws_iam_role` | Role assumed by Sentinel (OIDC web-identity or cross-account ExternalId) |
| `aws_iam_role_policy` | Inline S3 read policy (`GetObject`, `GetObjectVersion`, `ListBucket`) |
| `aws_sqs_queue` | Notification queue (`AzureSentinelNotifications-<bucket>`) |
| `aws_sqs_queue_policy` | Allows S3 to publish + Sentinel role to consume |
| `aws_s3_bucket_notification` | S3 → SQS event wiring (`s3:ObjectCreated:*`, optional `.gz` filter) |

## Authentication modes

### OIDC (default, recommended)

Uses AWS IAM web identity federation with Microsoft Entra ID as the identity provider. Sentinel authenticates using a short-lived JWT — **no long-lived credentials**.

```
Sentinel (Azure) → STS AssumeRoleWithWebIdentity → OIDC Provider (sts.windows.net/<tenant>/) → IAM Role
```

Trust policy condition:
```
"sts.windows.net/<tenant>/:aud" == "api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"
```

### external_id (legacy)

Trusts `arn:aws:iam::197857026523:root` (Microsoft's Sentinel AWS account) with a `sts:ExternalId` equal to your workspace ID. Included for compatibility with older Sentinel deployments.

## Usage

```hcl
module "aws_s3_connector" {
  source = "../../modules/aws-s3-connector"

  bucket_name           = "my-guardduty-logs-prod"
  sentinel_workspace_id = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

  # Optional overrides
  auth_mode        = "oidc"       # default
  filter_gzip_only = true         # default: only forward .gz files
  tags             = { Environment = "production" }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `bucket_name` | S3 bucket name | `string` | — | yes |
| `sentinel_workspace_id` | Sentinel workspace GUID | `string` | — | yes |
| `auth_mode` | `oidc` or `external_id` | `string` | `"oidc"` | no |
| `sentinel_tenant_id` | Azure AD tenant ID | `string` | commercial default | no |
| `sentinel_client_id` | Azure AD app client ID | `string` | commercial default | no |
| `sentinel_aws_account_id` | Microsoft's AWS account (legacy) | `string` | `197857026523` | no |
| `partition` | ARN partition (`arn:aws` / `arn:aws-us-gov`) | `string` | `"arn:aws"` | no |
| `iam_role_name` | Override IAM role name | `string` | `OIDC_Sentinel-<bucket>` | no |
| `sqs_queue_prefix` | SQS queue name prefix | `string` | `AzureSentinelNotifications` | no |
| `filter_prefix` | S3 key prefix filter | `string` | `""` | no |
| `filter_gzip_only` | Only notify on `.gz` files | `bool` | `true` | no |
| `enable_session_name_condition` | Add `sts:RoleSessionName` condition | `bool` | `false` | no |
| `create_oidc_provider` | Create the OIDC provider | `bool` | `true` | no |
| `enable_versioning` | Enable bucket versioning | `bool` | `false` | no |
| `tags` | Resource tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `role_arn` | IAM role ARN — provide to Sentinel data connector |
| `sqs_url` | SQS queue URL — provide to Sentinel data connector |
| `sqs_arn` | SQS queue ARN |
| `bucket_name` | S3 bucket name |
| `oidc_provider_arn` | OIDC provider ARN (null if not created) |

## GovCloud

Set `partition = "arn:aws-us-gov"` and configure the `aws` provider for `us-gov-*` regions. The commercial Sentinel tenant/client IDs still apply unless Microsoft provides GovCloud-specific values.

## Security notes

- **OIDC is strongly preferred** over `external_id` — tokens are short-lived and scoped to your tenant.
- The `enable_session_name_condition` variable can pin trust to your specific workspace ID for additional auditability.
- The SQS queue policy restricts `SendMessage` to your specific bucket ARN via `aws:SourceArn`, preventing message injection from other S3 sources.
- All bucket public-access blocks are enabled by default.
