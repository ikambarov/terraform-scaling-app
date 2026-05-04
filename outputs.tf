output "asg_name" {
  description = "Auto Scaling Group name for the app instances."
  value       = aws_autoscaling_group.app.name
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name."
  value       = aws_lb.app.dns_name
}

output "app_url" {
  description = "Application URL."
  value       = local.health_url
}

output "alarm_topic_arn" {
  description = "SNS topic ARN for alarms."
  value       = aws_sns_topic.alarms.arn
}

output "rds_endpoint" {
  description = "MySQL RDS endpoint."
  value       = aws_db_instance.mysql.endpoint
}

output "rds_secret_arn" {
  description = "Secrets Manager secret ARN containing MySQL connection details."
  value       = aws_db_instance.mysql.master_user_secret[0].secret_arn
}

output "dashboard_name" {
  description = "CloudWatch dashboard name."
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}
