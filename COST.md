# Cost Tracking

This document tracks two cost dimensions:
1. **AI cost to *produce* this project** (agent/session cost).
2. **Estimated Azure runtime cost to *run* the deployed solution.**

---

## 1. AI cost to produce (build cost)

| Session | Date | Agents / models | Work | Est. cost (USD) |
|---|---|---|---|---|
| 1 | 2026-06-30 | Coordinator (Claude Opus 4.8) + Sydnor sub-agent (Claude Sonnet 4.6, ~9 min, 25 tool calls) | Reverse-engineered the official Sentinel AWS-S3 connector scripts; authored 25-file Terraform repo (2 modules, 3 examples, docs); validated all modules; deployed + validated + destroyed the Azure half in Spava-Corp; published repo. | **~$9–14** |
| **Cumulative** | | | | **~$9–14** |

> Estimate. Token usage was not metered exactly; figure reflects one Opus
> coordinator session plus one Sonnet build sub-agent. Update each session.

**Outcomes (session 1):** ✅ Faithful Terraform of both connector halves ·
✅ `terraform validate` clean across all modules/examples · ✅ Real Azure
deployment in Spava-Corp (Online sub) validated + torn down · ✅ Discovered &
documented Sentinel's live AWS connectivity check (added `create_data_connector`
toggle) · ✅ Published public on GitHub. No CD shipped.

---

## 2. Estimated Azure runtime cost (ACR) — Azure half

This document estimates the ongoing Azure runtime costs for the resources deployed by the `sentinel-data-connector` module. All prices are USD estimates for the **East US** region; verify current rates at [azure.microsoft.com/pricing](https://azure.microsoft.com/pricing/).

## Resources and cost

| Resource | Pricing model | Estimated cost |
|---|---|---|
| `azurerm_resource_group` | Free | $0.00/month |
| `azurerm_sentinel_log_analytics_workspace_onboarding` | Free | $0.00/month |
| `azurerm_sentinel_data_connector_aws_s3` | Free (connector itself) | $0.00/month |
| **`azurerm_log_analytics_workspace`** | PerGB2018 ingestion + retention | See below |

## Log Analytics workspace costs (PerGB2018)

The workspace is the primary cost driver.

### Data ingestion

- **Rate:** ~$2.76/GB ingested (first 5 GB/day free per subscription)
- Cost scales linearly with the volume of AWS logs forwarded via S3/SQS.

### Data retention

- **First 31 days:** Included in the ingestion price
- **Days 32–90 (default retention):** ~$0.12/GB/month (interactive retention)
- **Days 91–730:** ~$0.026/GB/month (basic/archive tier, if configured)

### Microsoft Sentinel add-on

Microsoft Sentinel charges an additional fee on top of Log Analytics for data analyzed by Sentinel:

- **Pay-as-you-go:** ~$2.46/GB ingested into Sentinel-enabled tables
- **Commitment tiers** (100 GB/day and above) offer significant discounts — evaluate if daily ingestion exceeds 50 GB.

## Example monthly estimate

| Daily AWS log volume | Log Analytics ingestion | Sentinel add-on | Total/month |
|---|---|---|---|
| 1 GB/day | ~$2.76 | ~$2.46 | **~$5.22/day** (~$160/month) |
| 5 GB/day | ~$13.80 | ~$12.30 | **~$26.10/day** (~$780/month) |
| 10 GB/day | ~$27.60 | ~$24.60 | **~$52.20/day** (~$1,560/month) |

> These are rough estimates. Actual costs depend on your Azure region, negotiated EA/MCA discounts, and whether you qualify for the Defender for Cloud free data tier.

## Cost optimization tips

- Use the **Commitment Tier** pricing (100/200/300/400/500 GB/day) once your ingestion volume is predictable.
- Set `workspace_retention_days` to the minimum required by your compliance policy — extended retention adds cost.
- Consider configuring **Basic Logs** for high-volume, low-query tables to reduce ingestion cost at the expense of query capability.
- Filter log sources in S3 (use `filter_prefix` / `filter_gzip_only`) to avoid ingesting unnecessary data.

## AWS half costs

The AWS resources (S3, SQS, IAM) have negligible cost at typical log volumes:

- S3 storage: ~$0.023/GB/month
- SQS: first 1M requests/month free; $0.40/million thereafter
- IAM + OIDC provider: free
