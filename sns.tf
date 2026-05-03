resource "aws_sns_topic" "alarms" {
  name = "${local.resource_prefix}-alarms"

  tags = local.common_tags
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}
