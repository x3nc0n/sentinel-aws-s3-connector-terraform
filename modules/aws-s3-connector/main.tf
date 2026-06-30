data "aws_caller_identity" "current" {}

locals {
  # OIDC provider identity — strip https:// to form the condition key host
  oidc_provider_host = "sts.windows.net/${var.sentinel_tenant_id}/"
  oidc_provider_url  = "https://${local.oidc_provider_host}"
  oidc_provider_arn  = "${var.partition}:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${local.oidc_provider_host}"

  role_name  = coalesce(var.iam_role_name, "OIDC_Sentinel-${var.bucket_name}")
  queue_name = "${var.sqs_queue_prefix}-${var.bucket_name}"
}

# ── S3 Bucket ──────────────────────────────────────────────────────────────────

resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
  tags   = var.tags
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

# ── OIDC Identity Provider ─────────────────────────────────────────────────────
# Created only in OIDC mode. One provider per tenant URL per AWS account.
# Set create_oidc_provider = false if it already exists.

resource "aws_iam_openid_connect_provider" "sentinel" {
  count = var.auth_mode == "oidc" && var.create_oidc_provider ? 1 : 0

  url             = local.oidc_provider_url
  client_id_list  = [var.sentinel_client_id]
  thumbprint_list = ["626d44e704d1ceabe3bf0d53397464ac8080142c"]

  tags = var.tags
}

# ── IAM Role Trust Policies ────────────────────────────────────────────────────

data "aws_iam_policy_document" "oidc_assume" {
  count = var.auth_mode == "oidc" ? 1 : 0

  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    # Restrict to the Sentinel client (audience) — prevents token reuse by other apps
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_host}:aud"
      values   = [var.sentinel_client_id]
    }

    # Optional: pin sessions to this specific workspace for tighter auditing
    dynamic "condition" {
      for_each = var.enable_session_name_condition ? [1] : []
      content {
        test     = "StringEquals"
        variable = "sts:RoleSessionName"
        values   = ["MicrosoftSentinel_${var.sentinel_workspace_id}"]
      }
    }
  }
}

data "aws_iam_policy_document" "external_id_assume" {
  count = var.auth_mode == "external_id" ? 1 : 0

  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["${var.partition}:iam::${var.sentinel_aws_account_id}:root"]
    }

    actions = ["sts:AssumeRole"]

    # ExternalId prevents confused-deputy attacks from other Sentinel tenants
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [var.sentinel_workspace_id]
    }
  }
}

resource "aws_iam_role" "sentinel" {
  name = local.role_name

  assume_role_policy = var.auth_mode == "oidc" ? (
    data.aws_iam_policy_document.oidc_assume[0].json
    ) : (
    data.aws_iam_policy_document.external_id_assume[0].json
  )

  tags = var.tags
}

# ── IAM Role Inline Policy: S3 Read ───────────────────────────────────────────

data "aws_iam_policy_document" "s3_read" {
  statement {
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:ListBucket",
    ]

    resources = [
      "${var.partition}:s3:::${var.bucket_name}",
      "${var.partition}:s3:::${var.bucket_name}/*",
    ]
  }
}

resource "aws_iam_role_policy" "s3_read" {
  name   = "sentinel-s3-read"
  role   = aws_iam_role.sentinel.id
  policy = data.aws_iam_policy_document.s3_read.json
}

# ── SQS Queue ──────────────────────────────────────────────────────────────────

resource "aws_sqs_queue" "this" {
  name = local.queue_name
  tags = var.tags
}

data "aws_iam_policy_document" "sqs_policy" {
  # Statement 1 (from original scripts): allow S3 to publish event notifications
  statement {
    sid    = "allow s3 to send notification messages to SQS queue"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions   = ["SQS:SendMessage"]
    resources = [aws_sqs_queue.this.arn]

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["${var.partition}:s3:*:*:${var.bucket_name}"]
    }
  }

  # Statement 2 (from original scripts): allow Sentinel role to consume messages
  statement {
    sid    = "allow specific role to read/delete/change visibility of SQS messages and get queue url"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.sentinel.arn]
    }

    actions = [
      "SQS:ChangeMessageVisibility",
      "SQS:DeleteMessage",
      "SQS:ReceiveMessage",
      "SQS:GetQueueUrl",
    ]

    resources = [aws_sqs_queue.this.arn]
  }
}

resource "aws_sqs_queue_policy" "this" {
  queue_url = aws_sqs_queue.this.id
  policy    = data.aws_iam_policy_document.sqs_policy.json
}

# ── S3 → SQS Bucket Notification ──────────────────────────────────────────────

resource "aws_s3_bucket_notification" "this" {
  bucket = aws_s3_bucket.this.id

  queue {
    queue_arn     = aws_sqs_queue.this.arn
    events        = ["s3:ObjectCreated:*"]
    filter_prefix = var.filter_prefix
    filter_suffix = var.filter_gzip_only ? ".gz" : ""
  }

  # Ensure the queue policy exists before S3 attempts to validate delivery
  depends_on = [aws_sqs_queue_policy.this]
}
