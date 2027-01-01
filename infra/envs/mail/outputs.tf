output "forwarder_function_name" {
  value = aws_lambda_function.forwarder.function_name
}

output "forwarder_subscription_arn" {
  value = aws_sns_topic_subscription.forwarder.arn
}

output "mail_bucket" {
  value = aws_s3_bucket.mail.bucket
}

output "inbound_topic_arn" {
  value = aws_sns_topic.inbound.arn
}

output "inbound_triage_queue_url" {
  value = one(aws_sqs_queue.inbound_triage[*].url)
}

output "inbound_triage_queue_arn" {
  value = one(aws_sqs_queue.inbound_triage[*].arn)
}

output "inbound_triage_dlq_arn" {
  value = one(aws_sqs_queue.inbound_triage_dlq[*].arn)
}
