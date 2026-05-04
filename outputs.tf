output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.app.id
}

output "instance_public_ip" {
  description = "Elastic IP attached to the EC2 instance."
  value       = aws_eip.app.public_ip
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
