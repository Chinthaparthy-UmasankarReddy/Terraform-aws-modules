# # --- KMS Key (CMK) for State Encryption ---
# resource "aws_kms_key" "state" {
#   description             = "KMS key for encrypting Terraform remote state in ${var.bucket_name}"
#   deletion_window_in_days = 30
#   enable_key_rotation     = true
#   tags                    = local.common_tags
# }

# resource "aws_kms_alias" "state" {
#   name          = "alias/${var.kms_alias_name}"
#   target_key_id = aws_kms_key.state.key_id
  
# }

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

data "aws_iam_policy_document" "kms_state" {
  statement {
    sid       = "EnableRootAccountAdministration"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  statement {
    sid       = "AllowS3StateEncryption"
    effect    = "Allow"
    actions   = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

# --- KMS Key (CMK) for State Encryption ---
resource "aws_kms_key" "state" {
  description             = "KMS key for encrypting Terraform remote state in ${var.bucket_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms_state.json
  tags                    = local.common_tags
}

resource "aws_kms_alias" "state" {
  name          = "alias/${var.kms_alias_name}"
  target_key_id = aws_kms_key.state.key_id
}

# --- S3 Bucket for Remote State ---
resource "aws_s3_bucket" "state" {
  bucket = var.bucket_name
  tags   = local.common_tags

  lifecycle {
    prevent_destroy = false #true
  }
}

# Enforce bucket ownership (disables legacy ACLs)
resource "aws_s3_bucket_ownership_controls" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Enable versioning so corrupted or accidental state writes can be rolled back
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Server-side encryption with our CMK
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.state.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

# Lifecycle rule to clean up very old state versions & incomplete multipart uploads
resource "aws_s3_bucket_lifecycle_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    id     = "state-version-retention"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# Bucket policy: enforce TLS, enforce KMS encryption, and restrict state deletion
data "aws_iam_policy_document" "state" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      aws_s3_bucket.state.arn,
      "${aws_s3_bucket.state.arn}/*"
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  # Optional: explicitly allow only designated CI/CD / admin roles to touch state objects
  dynamic "statement" {
    for_each = length(var.allowed_principal_arns) > 0 ? [1] : []
    content {
      sid    = "AllowStateBucketAccess"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.allowed_principal_arns
      }

      actions = [
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject"
      ]

      resources = [
        aws_s3_bucket.state.arn,
        "${aws_s3_bucket.state.arn}/*.tfstate"
      ]
    }
  }

  # S3-native locking (.tflock) requires DeleteObject ONLY on .tflock files
  dynamic "statement" {
    for_each = length(var.allowed_principal_arns) > 0 ? [1] : []
    content {
      sid    = "AllowLockFileOperations"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.allowed_principal_arns
      }

      actions = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject"
      ]

      resources = ["${aws_s3_bucket.state.arn}/*.tflock"]
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.state.json
}

