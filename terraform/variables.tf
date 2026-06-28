variable "slack_webhook_url" {
  type        = string
  description = "The Incoming Webhook URL for Slack alerts"
  sensitive   = true # This hides it from printing in your terminal logs
}
