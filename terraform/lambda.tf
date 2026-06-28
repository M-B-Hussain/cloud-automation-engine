data "archive_file" "garbage_collector_zip" {
  type        = "zip"
  source_dir  = "../src/garbage_collector"
  output_path = "garbage_collector.zip"
}

resource "aws_lambda_function" "garbage_collector" {
  filename         = data.archive_file.garbage_collector_zip.output_path
  function_name    = "AssetGarbageCollector"
  role             = aws_iam_role.automation_role.arn # Use the role name from your iam.tf [2]
  handler          = "main.lambda_handler"
  runtime          = "python3.12"
  source_code_hash = data.archive_file.garbage_collector_zip.output_base64sha256

}
