# sentinel-aws-s3-connector-terraform

Terraform modules for deploying the **Microsoft Sentinel AWS S3 Data Connector** — both the AWS-side infrastructure (S3, SQS, IAM) and the Azure-side infrastructure (Log Analytics workspace, Sentinel onboarding, data connector resource).

This is a faithful Terraform reimplementation of the official Microsoft PowerShell setup scripts and CloudFormation template for the [Sentinel AWS S3 connector](https://learn.microsoft.com/azure/sentinel/connect-aws-s3).

> See [ATTRIBUTION.md](./ATTRIBUTION.md) for licensing details.

---

## Architecture overview

```
┌─────────────────────────────────────────────────────────────────────┐
│  AWS Account                                                        │
│                                                                     │
│  ┌────────────────┐  s3:ObjectCreated:*   ┌──────────────────────┐  │
│  │   S3 Bucket    │ ────────────────────► │   SQS Queue          │  │
│  │  (log source)  │  (filter: *.gz)       │  AzureSentinel-      │  │
│  └────────────────┘                       │  Notifications-<bkt> │  │
│                                           └──────────┬───────────┘  │
│  ┌────────────────┐                                  │ poll         │
│  │  IAM OIDC      │  AssumeRoleWithWebIdentity        │              │
│  │  Provider      │ ◄──────────────────────────────── │              │
│  │ sts.windows.net│                                  │              │
│  └───────┬────────┘                                  │              │
│          │ federated                                 │              │
│  ┌───────▼────────┐  s3:GetObject/ListBucket         │              │
│  │  IAM Role      │ ─────────────────────────────────►              │
│  │ OIDC_Sentinel- │                                                  │
│  │  <bucket>      │                                                  │
│  └────────────────┘                                                  │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│  Azure — Microsoft Sentinel                                         │
│                                                                     │
│  Resource Group                                                     │
│  └── Log Analytics Workspace (PerGB2018)                            │
│      └── Sentinel Onboarding                                        │
│          └── AWS S3 Data Connector                                  │
│              ├── aws_role_arn  ◄── IAM role ARN (AWS output)        │
│              └── sqs_urls      ◄── SQS queue URL (AWS output)       │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Source → Terraform mapping

| Original script / CloudFormation resource | Terraform resource |
|---|---|
| `New-AWSOpenIdConnectProvider` / `AWS::IAM::OIDCProvider` | `aws_iam_openid_connect_provider.sentinel` |
| `New-IAMRole` + web-identity trust policy / `AWS::IAM::Role` | `aws_iam_role.sentinel` |
| Inline role policy (`s3:Get*`, `s3:List*`) / `AWS::IAM::Policy` | `aws_iam_role_policy.s3_read` |
| `New-S3Bucket` / `AWS::S3::Bucket` | `aws_s3_bucket.this` |
| Public access block (applied by script) | `aws_s3_bucket_public_access_block.this` |
| `New-SQSQueue` / `AWS::SQS::Queue` | `aws_sqs_queue.this` |
| `Set-SQSQueueAttribute` (policy JSON) / `AWS::SQS::QueuePolicy` | `aws_sqs_queue_policy.this` |
| `Write-S3BucketNotification` / `NotificationConfiguration` | `aws_s3_bucket_notification.this` |
| PowerShell `Add-AzSentinelDataConnector` (AwsS3) | `azurerm_sentinel_data_connector_aws_s3` |
| `New-AzOperationalInsightsWorkspace` | `azurerm_log_analytics_workspace` |
| `New-AzResourceGroup` | `azurerm_resource_group` |

---

## OIDC trust explanation

The modern connector uses **OpenID Connect web-identity federation** between AWS IAM and Microsoft Entra ID (formerly Azure AD). When Sentinel needs to read from S3:

1. Sentinel requests a JWT from `https://sts.windows.net/<tenant>/`.
2. AWS STS validates the JWT signature against the OIDC provider thumbprint (`626d44e704d1ceabe3bf0d53397464ac8080142c`).
3. The trust policy condition `"sts.windows.net/<tenant>/:aud" == "<client_id>"` ensures only the Sentinel application can assume the role — other Entra apps in the same tenant cannot.
4. AWS STS issues a short-lived credential set. No long-lived AWS keys are stored in Azure.

This replaces the legacy **cross-account ExternalId** model (still supported via `auth_mode = "external_id"`), where the trust was based on Microsoft's fixed AWS account (`197857026523`) and a `sts:ExternalId` equal to your workspace GUID.

---

## Modules

| Module | Description |
|---|---|
| [`modules/aws-s3-connector`](./modules/aws-s3-connector/) | S3, SQS, IAM OIDC provider, IAM role, bucket notifications |
| [`modules/sentinel-data-connector`](./modules/sentinel-data-connector/) | Resource group, Log Analytics workspace, Sentinel onboarding, AWS S3 connector |

## Examples

| Example | Description |
|---|---|
| [`examples/aws-only`](./examples/aws-only/) | Deploy AWS resources only (outputs role ARN + SQS URL for manual Sentinel config) |
| [`examples/azure-only`](./examples/azure-only/) | Deploy Azure Sentinel; optionally attach the connector (`create_data_connector`) with pre-existing AWS ARN/URL values |
| [`examples/full`](./examples/full/) | Deploy both halves together, wiring AWS outputs to Azure |

---

## Quick start

### Prerequisites

- Terraform >= 1.5.0
- AWS credentials with IAM + S3 + SQS permissions
- Azure credentials (`az login` or service principal) with Contributor on the target subscription

### AWS only

```bash
cd examples/aws-only
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — at minimum set bucket_name and sentinel_workspace_id
terraform init
terraform plan
terraform apply
```

### Azure only (connect to existing AWS resources)

```bash
cd examples/azure-only
cp terraform.tfvars.example terraform.tfvars
# Set aws_role_arn and sqs_urls from your AWS deployment
terraform init && terraform apply
```

### Full (both halves)

See [`examples/full/README.md`](./examples/full/README.md) for the bootstrap procedure.

---

## Security notes

- **Prefer OIDC** (`auth_mode = "oidc"`). Tokens are short-lived and scoped to your Entra tenant — no stored secrets.
- **`enable_session_name_condition`** (default: off) adds `sts:RoleSessionName = MicrosoftSentinel_<workspace_id>` to the trust, pinning the role to a single workspace for enhanced auditability.
- The SQS `SendMessage` permission is restricted to your specific bucket ARN via `aws:SourceArn` (prevents injection from other S3 sources).
- S3 bucket public access is fully blocked by default.
- No secrets, access keys, or credentials are stored in Terraform state by these modules.

---

## Validated deployment

The Azure half of this configuration was deployed and validated against a live
Microsoft Sentinel workspace on **2026-06-30**:

| Resource | Result |
|---|---|
| `azurerm_resource_group` | ✅ Created — provisioningState `Succeeded` |
| `azurerm_log_analytics_workspace` (PerGB2018) | ✅ Created |
| `azurerm_sentinel_log_analytics_workspace_onboarding` | ✅ Created — Sentinel enabled (`SecurityInsights(...)`) |
| `azurerm_sentinel_data_connector_aws_s3` | ✅ HCL validated — see note below |

`terraform validate` passes for **all** modules and examples (`aws-only`,
`azure-only`, `full`), and `terraform fmt` is clean. The Azure foundation
(`create_data_connector = false`) applied, validated, and destroyed cleanly
(`Apply complete! 3 added` → `Destroy complete! 3 destroyed`). No CI/CD was
deployed.

### Note: the connector performs a live AWS connectivity check

When `azurerm_sentinel_data_connector_aws_s3` is created, Microsoft Sentinel
**immediately attempts `sts:AssumeRoleWithWebIdentity`** against the supplied
`aws_role_arn`. Creation therefore requires a real, correctly-configured AWS
OIDC provider + IAM role that already trusts the workspace; otherwise Azure
returns:

```
Status=400 Code="BadRequest" Message="Connectivity check failed:
Status code:S3B40029, Message: Failed to fetch authentication token for
arn:aws:iam::<acct>:role/OIDC_Sentinel-... Please make sure that the
OpenIDConnect provider and Assume role trust relationship are configured
correctly to allow sts:AssumeRoleWithWebIdentity operation"
```

This is expected behaviour. Deploy the [`examples/full`](./examples/full/) flow
(or apply the AWS half first), or set `create_data_connector = false` to stand
up only the workspace + Sentinel onboarding and wire the connector once the AWS
side exists.

---

## Requirements

| Name | Version |
|---|---|
| Terraform | >= 1.5.0 |
| AWS provider | ~> 5.0 |
| AzureRM provider | ~> 4.0 |
