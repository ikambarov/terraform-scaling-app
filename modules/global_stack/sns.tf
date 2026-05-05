resource "aws_sns_topic" "alarms" {
  name = "${var.global_resource_prefix}-alarms"

  tags = var.global_tags
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}
