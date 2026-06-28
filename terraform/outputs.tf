
# Fix the garbage collector output by referencing the resource directly
output "garbage_collector_lambda_arn" {
  description = "ARN of the Asset Garbage Collector Lambda"
  value       = aws_lambda_function.garbage_collector.arn
}

output "nightly_cleanup_rule_arn" {
  description = "ARN of the EventBridge nightly cleanup rule"
  value       = aws_cloudwatch_event_rule.nightly_cleanup.arn
}

# Add outputs for your brand new security tools!
output "security_enforcer_lambda_arn" {
  description = "ARN of the Security Drift Enforcer Lambda"
  value       = aws_lambda_function.security_enforcer.arn
}

output "sg_change_rule_arn" {
  description = "ARN of the Security Group change EventBridge rule"
  value       = aws_cloudwatch_event_rule.sg_change_rule.arn
}