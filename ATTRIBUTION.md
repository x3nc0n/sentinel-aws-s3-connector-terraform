# Attribution

This repository is a Terraform reimplementation of the AWS S3 Data Connector setup
resources originally published by Microsoft in the
[Azure/Azure-Sentinel](https://github.com/Azure/Azure-Sentinel) repository under the
**MIT License**.

## Original source materials

| Resource | Location |
|---|---|
| PowerShell setup script (`CreateDataConnector_S3.ps1`) | `DataConnectors/AWS-S3/` in Azure/Azure-Sentinel |
| CloudFormation template (`CloudFormation.json`) | `DataConnectors/AWS-S3/` in Azure/Azure-Sentinel |
| Microsoft Sentinel AWS S3 connector documentation | https://learn.microsoft.com/azure/sentinel/connect-aws-s3 |

**Original license:** MIT License — Copyright (c) Microsoft Corporation

## What this repository adds

This project translates the original scripts and CloudFormation template into
idiomatic, modular Terraform (HCL), adding:

- Support for both the modern OIDC web-identity federation model and the legacy
  cross-account ExternalId model, selectable via a single variable.
- Partition-aware ARN construction for GovCloud compatibility.
- Reusable, composable modules for independent AWS-only or Azure-only deployments.
- Native `azurerm` provider resources for the Azure/Sentinel half.

This is an **independent reimplementation** and is not affiliated with or endorsed by Microsoft.
