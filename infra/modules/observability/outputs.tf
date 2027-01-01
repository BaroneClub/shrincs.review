output "alerts_topic_arn" {
  value = aws_sns_topic.alerts.arn
}

output "alerts_triage_queue_arn" {
  value = one(aws_sqs_queue.alerts_triage[*].arn)
}

output "alerts_triage_queue_url" {
  value = one(aws_sqs_queue.alerts_triage[*].url)
}

output "alerts_triage_dlq_arn" {
  value = one(aws_sqs_queue.alerts_triage_dlq[*].arn)
}
