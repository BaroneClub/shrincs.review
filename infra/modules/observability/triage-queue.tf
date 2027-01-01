# SNS -> SQS fan-out for the dedicated triage box (pull-only, zero inbound ports).
# Receives structured CloudWatch Alarm, EventBridge security, and Budgets JSON directly from
# aws_sns_topic.alerts without going through SES (immune to SES sandbox quota exhaustion and
# external email spoofing). Intentionally excluded from sqs_dlq_names so a paused triage box
# cannot page ops+alerts@ or create an alarm feedback loop.

resource "aws_sqs_queue" "alerts_triage_dlq" {
  count                     = var.enable_alerts_triage_queue ? 1 : 0
  name                      = "${var.name_prefix}-alerts-triage-dlq"
  message_retention_seconds = 1209600 # 14 days
  sqs_managed_sse_enabled   = true
}

resource "aws_sqs_queue" "alerts_triage" {
  count                      = var.enable_alerts_triage_queue ? 1 : 0
  name                       = "${var.name_prefix}-alerts-triage"
  visibility_timeout_seconds = 1800   # 30 min: covers long-running agent diagnosis + local test verification
  message_retention_seconds  = 345600 # 4 days
  receive_wait_time_seconds  = 20     # long polling
  sqs_managed_sse_enabled    = true
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.alerts_triage_dlq[0].arn
    maxReceiveCount     = 3
  })
}

resource "aws_sqs_queue_policy" "alerts_triage" {
  count     = var.enable_alerts_triage_queue ? 1 : 0
  queue_url = aws_sqs_queue.alerts_triage[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowAlertsSnsPublish"
        Effect    = "Allow"
        Principal = { Service = "sns.amazonaws.com" }
        Action    = "sqs:SendMessage"
        Resource  = aws_sqs_queue.alerts_triage[0].arn
        Condition = {
          ArnEquals    = { "aws:SourceArn" = aws_sns_topic.alerts.arn }
          StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id }
        }
      },
      {
        Sid       = "TlsOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "sqs:*"
        Resource  = aws_sqs_queue.alerts_triage[0].arn
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      }
    ]
  })
}

resource "aws_sqs_queue_policy" "alerts_triage_dlq" {
  count     = var.enable_alerts_triage_queue ? 1 : 0
  queue_url = aws_sqs_queue.alerts_triage_dlq[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "TlsOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "sqs:*"
        Resource  = aws_sqs_queue.alerts_triage_dlq[0].arn
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      }
    ]
  })
}

resource "aws_sns_topic_subscription" "alerts_triage" {
  count                = var.enable_alerts_triage_queue ? 1 : 0
  topic_arn            = aws_sns_topic.alerts.arn
  protocol             = "sqs"
  endpoint             = aws_sqs_queue.alerts_triage[0].arn
  raw_message_delivery = false
  depends_on           = [aws_sqs_queue_policy.alerts_triage]
}
