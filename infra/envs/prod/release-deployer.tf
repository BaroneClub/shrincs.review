# Sigstore-attested backend release deployer (`infra/lambdas/release-deployer/`, T-25, ADRs 5050/5051/5100).
# Pulls `backend-current` published by `.github/workflows/release.yml`, verifies the offline Sigstore bundle,
# stages changed `api-host` and `merge-train` archives to S3 `releases/*`, updates changed Lambda function zips,
# and invokes `/usr/local/sbin/shrincs-install-release` over SSM on the two named EC2 hosts.

locals {
  release_deployer_count    = var.enable_release_deployer ? 1 : 0
  release_deployer_fn       = "${var.name_prefix}-release-deployer"
  release_deployer_zip      = "${var.lambda_dist_dir}/release-deployer.zip"
  release_deployer_train_id = var.enable_merge_train ? one(module.merge_train[*].instance_id) : "disabled"
  release_deployer_host_arns = compact([
    "arn:aws:ec2:${var.region}:${var.account_id}:instance/${module.web_host.instance_id}",
    var.enable_merge_train ? "arn:aws:ec2:${var.region}:${var.account_id}:instance/${one(module.merge_train[*].instance_id)}" : "",
  ])
}

data "aws_iam_policy_document" "release_deployer_assume" {
  count = local.release_deployer_count
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "release_deployer" {
  count              = local.release_deployer_count
  name               = "${var.name_prefix}-release-deployer"
  assume_role_policy = data.aws_iam_policy_document.release_deployer_assume[0].json
  tags               = { "shrincs:role" = "release-deployer" }
}

resource "aws_cloudwatch_log_group" "release_deployer" {
  count             = local.release_deployer_count
  name              = "/aws/lambda/${local.release_deployer_fn}"
  retention_in_days = 30
}

data "aws_iam_policy_document" "release_deployer" {
  count = local.release_deployer_count

  statement {
    sid       = "ReleasesPrefixOnly"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${module.web_host.artifacts_bucket_arn}/releases/*"]
  }

  statement {
    sid       = "ListReleasesPrefixOnly"
    actions   = ["s3:ListBucket"]
    resources = [module.web_host.artifacts_bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["releases/", "releases/*"]
    }
  }

  statement {
    sid       = "ListPlatformLambdas"
    actions   = ["lambda:ListFunctions"]
    resources = ["*"]
  }

  statement {
    sid       = "UpdatePlatformLambdaCodeOnly"
    actions   = ["lambda:GetFunctionConfiguration", "lambda:UpdateFunctionCode"]
    resources = ["arn:aws:lambda:${var.region}:${var.account_id}:function:${var.name_prefix}-*"]
  }

  statement {
    sid       = "RunHostInstallerDocument"
    actions   = ["ssm:SendCommand"]
    resources = ["arn:aws:ssm:${var.region}::document/AWS-RunShellScript"]
  }

  statement {
    sid       = "RunHostInstallerInstances"
    actions   = ["ssm:SendCommand"]
    resources = local.release_deployer_host_arns
  }

  statement {
    sid       = "PollHostInstallerInvocation"
    actions   = ["ssm:GetCommandInvocation"]
    resources = ["*"]
  }

  statement {
    sid       = "Logs"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.release_deployer[0].arn}:*"]
  }
}

resource "aws_iam_role_policy" "release_deployer" {
  count  = local.release_deployer_count
  name   = "release-deployer"
  role   = aws_iam_role.release_deployer[0].id
  policy = data.aws_iam_policy_document.release_deployer[0].json
}

resource "aws_lambda_function" "release_deployer" {
  count                          = local.release_deployer_count
  function_name                  = local.release_deployer_fn
  role                           = aws_iam_role.release_deployer[0].arn
  filename                       = local.release_deployer_zip
  source_code_hash               = fileexists(local.release_deployer_zip) ? filebase64sha256(local.release_deployer_zip) : null
  handler                        = "index.handler"
  runtime                        = "nodejs22.x"
  architectures                  = ["arm64"]
  memory_size                    = 2048
  timeout                        = 900
  reserved_concurrent_executions = 1

  ephemeral_storage {
    size = 4096
  }

  environment {
    variables = merge({
      PLATFORM_REPO               = var.platform_repo
      BROKER_FUNCTION_NAME        = "none"
      ARTIFACTS_BUCKET            = module.web_host.artifacts_bucket
      RELEASE_PREFIX              = "releases/"
      API_HOST_INSTANCE_ID        = module.web_host.instance_id
      MERGE_TRAIN_INSTANCE_ID     = local.release_deployer_train_id
      LAMBDA_NAME_PREFIX          = var.name_prefix
      RELEASE_TAG                 = var.backend_release_tag
      WORKFLOW_PATH               = var.backend_attestation_workflow
      ATTESTATION_SIGNER_WORKFLOW = "${var.platform_repo}/${var.backend_attestation_workflow}"
      ATTESTATION_REF             = "refs/heads/main"
      DEPLOY_HOSTS                = tostring(var.release_deployer_hosts_enabled)
      DEPLOY_LAMBDAS              = tostring(var.release_deployer_lambdas_enabled)
    }, var.min_backend_sha == "" ? {} : { MIN_BACKEND_SHA = var.min_backend_sha })
  }

  depends_on = [aws_cloudwatch_log_group.release_deployer]
  tags       = { "shrincs:role" = "release-deployer" }
}

resource "aws_cloudwatch_event_rule" "release_deployer" {
  count               = local.release_deployer_count
  name                = local.release_deployer_fn
  schedule_expression = var.release_deployer_schedule
}

resource "aws_cloudwatch_event_target" "release_deployer" {
  count = local.release_deployer_count
  rule  = aws_cloudwatch_event_rule.release_deployer[0].name
  arn   = aws_lambda_function.release_deployer[0].arn
}

resource "aws_lambda_permission" "release_deployer_schedule" {
  count         = local.release_deployer_count
  statement_id  = "events-schedule"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.release_deployer[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.release_deployer[0].arn
}

resource "aws_cloudwatch_log_metric_filter" "release_deployer_rejected" {
  count          = local.release_deployer_count
  name           = "${var.name_prefix}-release-deployer-rejected"
  log_group_name = aws_cloudwatch_log_group.release_deployer[0].name
  pattern        = "{ $.msg = \"release-deployer.rejected\" }"
  metric_transformation {
    name      = "ReleaseDeployerRejected"
    namespace = "Shrincs/Release"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "release_deployer_rejected" {
  count               = local.release_deployer_count
  alarm_name          = "${var.name_prefix}-release-deployer-rejected"
  namespace           = "Shrincs/Release"
  metric_name         = "ReleaseDeployerRejected"
  statistic           = "Sum"
  period              = 3600
  evaluation_periods  = 1
  threshold           = 2
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [module.observability.alerts_topic_arn]
}
