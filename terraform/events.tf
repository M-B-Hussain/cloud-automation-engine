resource "aws_cloudwatch_event_rule" "nightly_cleanup" {
  name                = "nightly-asset-cleanup"
  description         = "Triggers the Asset Garbage Collector nightly"
  schedule_expression = "cron(0 0 * * ? *)" # Runs every night at midnight [1, 3]
}

resource "aws_cloudwatch_event_target" "cleanup_target" {
  rule      = aws_cloudwatch_event_rule.nightly_cleanup.name
  target_id = "GarbageCollector"
  arn       = aws_lambda_function.garbage_collector.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.garbage_collector.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.nightly_cleanup.arn
}
