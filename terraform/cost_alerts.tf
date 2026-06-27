data "archive_file" "cost_alerter_zip" {
  type        = "zip"
  source_dir  = "../src/cost_alerter"
  output_path = "cost_alerter.zip"
}

resource "aws_lambda_function" "cost_alerter" {
  filename         = data.archive_file.cost_alerter_zip.output_path
  function_name    = "CostSpikeAlerter"
  role             = aws_iam_role.automation_role.arn
  handler          = "main.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = data.archive_file.cost_alerter_zip.output_base64sha256

  environment {
    variables = {
      SLACK_WEBHOOK_URL = "YOUR_SLACK_WEBHOOK_URL_HERE" # Replace with your actual URL
    }
  }
}

resource "aws_cloudwatch_event_rule" "morning_report" {
  name                = "morning-cost-report"
  description         = "Triggers the Cost Alerter every morning"
  schedule_expression = "cron(0 9 * * ? *)" # Runs every morning at 9:00 AM UTC
}

resource "aws_cloudwatch_event_target" "cost_target" {
  rule      = aws_cloudwatch_event_rule.morning_report.name
  target_id = "CostSpikeAlerter"
  arn       = aws_lambda_function.cost_alerter.arn
}

resource "aws_lambda_permission" "allow_eventbridge_cost" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cost_alerter.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.morning_report.arn
}
