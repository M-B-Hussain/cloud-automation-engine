output "lambda_function_arn" {
  value = aws_lambda_function.garbage_collector.arn
}

output "event_rule_arn" {
  value = aws_cloudwatch_event_rule.nightly_cleanup.arn
}
