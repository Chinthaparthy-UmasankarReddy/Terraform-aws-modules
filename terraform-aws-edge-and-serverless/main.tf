# --- ACM Certificate & DNS Validation ---
resource "aws_acm_certificate" "this" {
  count = var.create_acm_certificate ? 1 : 0

  domain_name               = var.domain_name
  subject_alternative_names = var.subject_alternative_names
  validation_method         = "DNS"

  tags = merge(local.common_tags, {
    Name = var.domain_name
  })

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = var.domain_name != null && var.domain_name != ""
      error_message = "domain_name is required when create_acm_certificate is true."
    }
  }
}

resource "aws_route53_record" "acm_validation" {
  for_each = local.acm_validation_records

  allow_overwrite = true
  zone_id         = var.route53_zone_id
  name            = each.value.name
  type            = each.value.type
  ttl             = var.acm_validation_ttl
  records         = [each.value.record]
}

resource "aws_acm_certificate_validation" "this" {
  count = var.create_acm_certificate && var.create_dns_validation_records && var.route53_zone_id != null ? 1 : 0

  certificate_arn         = aws_acm_certificate.this[0].arn
  validation_record_fqdns = [for r in aws_route53_record.acm_validation : r.fqdn]
}

# --- Standardized Lambda Packaging ---
data "archive_file" "lambda_zip" {
  for_each = local.packaged_lambdas

  type        = "zip"
  source_dir  = "${path.module}/src/log-hygiene"
  output_path = "${path.module}/.terraform/log-hygiene.zip"
  # source_dir  = each.value.source_dir
  # output_path = "${path.module}/.build/${var.name_prefix}-${each.key}.zip"
}

# --- CloudWatch Log Groups (Encrypted + Retained) ---
resource "aws_cloudwatch_log_group" "lambda" {
  for_each = var.lambda_functions

  name              = "/aws/lambda/${var.name_prefix}-${each.key}"
  retention_in_days = each.value.log_retention_days
  kms_key_id        = var.kms_key_arn
  tags              = local.common_tags
}

# --- IAM Execution Roles (Least-Privilege + Optional VPC ENI) ---
data "aws_iam_policy_document" "lambda_assume" {
  for_each = var.lambda_functions

  statement {
    sid     = "AllowLambdaAssume"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda" {
  for_each = var.lambda_functions

  name               = "${var.name_prefix}-lambda-${each.key}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume[each.key].json
  tags               = local.common_tags
}

data "aws_iam_policy_document" "lambda_base" {
  for_each = var.lambda_functions

  statement {
    sid    = "WriteCloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      aws_cloudwatch_log_group.lambda[each.key].arn,
      "${aws_cloudwatch_log_group.lambda[each.key].arn}:*"
    ]
  }

  dynamic "statement" {
    for_each = length(each.value.policy_statements) > 0 ? each.value.policy_statements : []
    content {
      sid       = statement.value.sid
      effect    = statement.value.effect
      actions   = statement.value.actions
      resources = statement.value.resources
    }
  }
}

resource "aws_iam_role_policy" "lambda_base" {
  for_each = var.lambda_functions

  name   = "${var.name_prefix}-lambda-${each.key}-policy"
  role   = aws_iam_role.lambda[each.key].id
  policy = data.aws_iam_policy_document.lambda_base[each.key].json
}

resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  for_each = local.vpc_enabled_lambdas

  role       = aws_iam_role.lambda[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# --- Lambda Functions ---
resource "aws_lambda_function" "this" {
  for_each = var.lambda_functions

  function_name = "${var.name_prefix}-${each.key}"
  description   = each.value.description
  role          = aws_iam_role.lambda[each.key].arn
  runtime       = each.value.runtime
  handler       = each.value.handler
  memory_size   = each.value.memory_size
  timeout       = each.value.timeout
  kms_key_arn   = var.kms_key_arn

  filename         = contains(keys(local.packaged_lambdas), each.key) ? data.archive_file.lambda_zip[each.key].output_path : null
  source_code_hash = contains(keys(local.packaged_lambdas), each.key) ? data.archive_file.lambda_zip[each.key].output_base64sha256 : null

  s3_bucket         = contains(keys(local.packaged_lambdas), each.key) ? null : each.value.artifact_s3_bucket
  s3_key            = contains(keys(local.packaged_lambdas), each.key) ? null : each.value.artifact_s3_key
  s3_object_version = contains(keys(local.packaged_lambdas), each.key) ? null : each.value.artifact_s3_object_ver

  dynamic "environment" {
    for_each = length(each.value.environment_variables) > 0 ? [1] : []
    content {
      variables = each.value.environment_variables
    }
  }

  dynamic "vpc_config" {
    for_each = contains(keys(local.vpc_enabled_lambdas), each.key) ? [1] : []
    content {
      subnet_ids         = each.value.vpc_subnet_ids
      security_group_ids = each.value.vpc_security_group_ids
    }
  }

  tracing_config {
    mode = "Active"
  }

  tags = merge(local.common_tags, {
    Function = each.key
  })

  depends_on = [
    aws_cloudwatch_log_group.lambda,
    aws_iam_role_policy.lambda_base,
    aws_iam_role_policy_attachment.lambda_vpc
  ]
}