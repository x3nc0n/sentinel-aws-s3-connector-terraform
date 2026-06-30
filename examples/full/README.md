# Full Example — AWS + Azure

Deploys both the AWS resources (S3, SQS, IAM) and the Azure resources (resource group, Log Analytics workspace, Sentinel onboarding, and AWS S3 data connector) in a single Terraform root module.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│  AWS Account                                                    │
│                                                                 │
│  ┌──────────────┐    s3:ObjectCreated:*    ┌─────────────────┐  │
│  │  S3 Bucket   │ ───────────────────────► │   SQS Queue     │  │
│  │  (log source)│                          │  (notifications)│  │
│  └──────────────┘                          └────────┬────────┘  │
│                                                     │           │
│  ┌──────────────┐  AssumeRoleWithWebIdentity        │           │
│  │  IAM Role    │ ◄── Sentinel (Azure) ─────────────┘           │
│  │  (OIDC trust)│                                               │
│  └──────────────┘                                               │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────┐
│  Azure / Microsoft Sentinel                                     │
│                                                                 │
│  Log Analytics Workspace                                        │
│  └── Sentinel Onboarding                                        │
│      └── AWS S3 Data Connector                                  │
│          ├── aws_role_arn  ◄── (from AWS module output)         │
│          └── sqs_urls      ◄── (from AWS module output)         │
└─────────────────────────────────────────────────────────────────┘
```

## Bootstrap: first-time deployment

The AWS trust policy can reference your Sentinel workspace ID (for `sts:RoleSessionName` condition or legacy `ExternalId`). This creates a dependency:

- AWS module needs `sentinel_workspace_id`
- Azure module outputs `workspace_customer_id`

### Option A — Provide the workspace ID as a variable (recommended)

If you have an existing workspace GUID (e.g., from a prior deployment or from the Azure portal), set it directly:

```hcl
sentinel_workspace_id = "your-workspace-guid"
```

For OIDC mode with `enable_session_name_condition = false` (the default), the workspace ID is stored in the trust policy but not evaluated — any valid GUID works.

### Option B — Two-phase apply

Use `-target` to deploy the Azure workspace first, then wire the output:

```bash
# Phase 1: create the workspace only
terraform apply -target=module.sentinel_connector.azurerm_log_analytics_workspace.this

# Get the workspace customer ID
terraform output workspace_customer_id

# Phase 2: update terraform.tfvars with the workspace ID, then apply everything
terraform apply
```

## Credentials required

| Provider | Credentials |
|---|---|
| AWS | `AWS_ACCESS_KEY_ID` + `AWS_SECRET_ACCESS_KEY`, or IAM role via instance profile / AWS SSO |
| Azure | `az login`, or service principal via `ARM_CLIENT_ID` + `ARM_CLIENT_SECRET` + `ARM_TENANT_ID` + `ARM_SUBSCRIPTION_ID` |

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init
terraform plan
terraform apply
```
