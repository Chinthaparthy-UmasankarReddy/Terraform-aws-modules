# --- GitHub Actions OIDC Provider (Account-level) ---
resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url             = local.oidc_url
  client_id_list  = var.oidc_client_id_list
  thumbprint_list = var.oidc_thumbprint_list

  tags = merge(local.common_tags, {
    Name = "github-actions-oidc"
  })
}

# --- Trust Policies (Strict aud + sub matching) ---
data "aws_iam_policy_document" "github_oidc_trust" {
  for_each = var.terraform_roles

  statement {
    sid     = "AllowGitHubActionsOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = var.oidc_client_id_list
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = each.value.subject_claims
    }
  }
}

# --- IAM Execution Roles ---
resource "aws_iam_role" "terraform_cicd" {
  for_each = var.terraform_roles

  name                 = "${var.name_prefix}-${each.key}"
  description          = each.value.description
  assume_role_policy   = data.aws_iam_policy_document.github_oidc_trust[each.key].json
  max_session_duration = each.value.max_session_duration
  permissions_boundary = var.permission_boundary_arn

  tags = merge(local.common_tags, {
    RolePurpose = each.key
  })

  lifecycle {
    precondition {
      condition     = var.create_oidc_provider || (var.oidc_provider_arn != null && var.oidc_provider_arn != "")
      error_message = "oidc_provider_arn must be supplied when create_oidc_provider is false."
    }
  }
}

# --- Remote State Access Policy (Plan = read, Apply = read/write + .tflock) ---
data "aws_iam_policy_document" "terraform_state" {
  for_each = var.terraform_roles

  statement {
    sid    = "ListStateBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [var.terraform_state_bucket_arn]
  }

  statement {
    sid    = "ReadStateObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject"
    ]
    resources = [
      for prefix in each.value.state_key_prefixes :
      "${var.terraform_state_bucket_arn}/${trimprefix(prefix, "/")}"
    ]
  }

  dynamic "statement" {
    for_each = each.value.allow_state_write ? [1] : []
    content {
      sid    = "WriteStateAndLockObjects"
      effect = "Allow"
      actions = [
        "s3:PutObject",
        "s3:DeleteObject"
      ]
      resources = [
        for prefix in each.value.state_key_prefixes :
        "${var.terraform_state_bucket_arn}/${trimprefix(prefix, "/")}"
      ]
    }
  }

  statement {
    sid    = "UseStateKMSKey"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:DescribeKey"
    ]
    resources = [var.terraform_state_kms_key_arn]
  }

  dynamic "statement" {
    for_each = each.value.allow_state_write ? [1] : []
    content {
      sid    = "EncryptStateWithKMSKey"
      effect = "Allow"
      actions = [
        "kms:Encrypt",
        "kms:GenerateDataKey*"
      ]
      resources = [var.terraform_state_kms_key_arn]
    }
  }
}

resource "aws_iam_policy" "terraform_state" {
  for_each = var.terraform_roles

  name        = "${var.name_prefix}-${each.key}-state"
  description = "Scoped S3 + KMS state policy for ${var.name_prefix}-${each.key}"
  policy      = data.aws_iam_policy_document.terraform_state[each.key].json
  tags        = local.common_tags
}

resource "aws_iam_role_policy_attachment" "terraform_state" {
  for_each = var.terraform_roles

  role       = aws_iam_role.terraform_cicd[each.key].name
  policy_arn = aws_iam_policy.terraform_state[each.key].arn
}

# --- Caller Identity Guard (Optional) ---
data "aws_iam_policy_document" "sts_caller_check" {
  count = anytrue([for _, r in var.terraform_roles : r.enable_sts_caller_check]) ? 1 : 0

  statement {
    sid       = "AllowGetCallerIdentity"
    effect    = "Allow"
    actions   = ["sts:GetCallerIdentity"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "sts_caller_check" {
  count = length(data.aws_iam_policy_document.sts_caller_check) > 0 ? 1 : 0

  name        = "${var.name_prefix}-sts-identity"
  description = "Allows Terraform pipelines to verify assumed STS identity"
  policy      = data.aws_iam_policy_document.sts_caller_check[0].json
  tags        = local.common_tags
}

resource "aws_iam_role_policy_attachment" "sts_caller_check" {
  for_each = {
    for k, r in var.terraform_roles : k => r if r.enable_sts_caller_check
  }

  role       = aws_iam_role.terraform_cicd[each.key].name
  policy_arn = aws_iam_policy.sts_caller_check[0].arn
}

# --- Caller-Supplied Least-Privilege Policies (e.g., network/eks/data scopes) ---
resource "aws_iam_policy" "custom" {
  for_each = local.role_custom_policies

  name        = "${var.name_prefix}-${each.value.role_key}-${each.value.policy_key}"
  description = "Scoped custom policy (${each.value.policy_key}) for ${each.value.role_key}"
  policy      = each.value.policy_json
  tags        = local.common_tags
}

resource "aws_iam_role_policy_attachment" "custom" {
  for_each = local.role_custom_policies

  role       = aws_iam_role.terraform_cicd[each.value.role_key].name
  policy_arn = aws_iam_policy.custom[each.key].arn
}

# --- Read-Only AWS Managed Policy Attachments (e.g., for plan roles) ---
resource "aws_iam_role_policy_attachment" "read_only" {
  for_each = local.role_managed_attachments

  role       = aws_iam_role.terraform_cicd[each.value.role_key].name
  policy_arn = each.value.policy_arn
}