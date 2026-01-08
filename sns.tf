# -----------------------------------------------------------------------------
# 6. Observabilidad y Alertas (SNS)
# -----------------------------------------------------------------------------

resource "aws_sns_topic" "alerts_topic" {
  name = "${var.project_name}-latency-alerts"
}

# Example subscription (Email - user would need to confirm)
# resource "aws_sns_topic_subscription" "user_updates_sqs_target" {
#   topic_arn = aws_sns_topic.alerts_topic.arn
#   protocol  = "email"
#   endpoint  = "admin@example.com"
# }
