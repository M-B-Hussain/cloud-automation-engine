data "archive_file" "security_enforcer_zip" {
  type        = "zip"
  source_dir  = "../src/security_enforcer"
  output_path = "security_enforcer.zip"
}

resource "aws_lambda_function" "security_enforcer" {
  filename         = data.archive_file.security_enforcer_zip.output_path
  function_name    = "SecurityDriftEnforcer"
  role             = aws_iam_role.automation_role.arn
  handler          = "main.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = data.archive_file.security_enforcer_zip.output_base64sha256

  environment {
    variables = {
      SLACK_WEBHOOK_URL = "YOUR_WEBHOOK_URL_HERE" # Use your existing Slack webhook URL
    }
  }
}

# EventBridge Rule to capture Security Group changes via CloudTrail API calls
resource "aws_cloudwatch_event_rule" "sg_change_rule" {
  name        = "capture-sg-changes"
  description = "Intercepts Security Group Ingress changes"

  event_pattern = jsonencode({
    "source" : ["aws.ec2"],
    "detail-type" : ["AWS API Call via CloudTrail"],
    "detail" : {
      "eventSource" : ["ec2.amazonaws.com"],
      "eventName" : ["AuthorizeSecurityGroupIngress"]
    }
  })
}

resource "aws_cloudwatch_event_target" "security_target" {
  rule      = aws_cloudwatch_event_rule.sg_change_rule.name
  target_id = "SecurityDriftEnforcer"
  arn       = aws_lambda_function.security_enforcer.arn
}

resource "aws_lambda_permission" "allow_eventbridge_security" {
  statement_id  = "AllowExecutionFromEventBridgeSecurity"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.security_enforcer.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.sg_change_rule.arn
}
