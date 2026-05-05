output "primary_asg_name" {
  description = "Primary region Auto Scaling Group name for the app instances."
  value       = module.primary.asg_name
}

output "secondary_asg_name" {
  description = "Secondary region Auto Scaling Group name for the app instances."
  value       = module.secondary.asg_name
}

output "primary_alb_dns_name" {
  description = "Primary region Application Load Balancer DNS name."
  value       = module.primary.alb_dns_name
}

output "secondary_alb_dns_name" {
  description = "Secondary region Application Load Balancer DNS name."
  value       = module.secondary.alb_dns_name
}

output "cloudfront_distribution_domain_name" {
  description = "CloudFront distribution domain name."
  value       = module.global.cloudfront_distribution_domain_name
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID."
  value       = module.global.cloudfront_distribution_id
}

output "origin_domain_name" {
  description = "CloudFront origin DNS name with Route 53 failover records."
  value       = local.origin_domain_name
}

output "app_url" {
  description = "Application URL."
  value       = local.health_url
}

output "primary_alarm_topic_arn" {
  description = "Primary region SNS topic ARN for alarms."
  value       = module.primary.alarm_topic_arn
}

output "secondary_alarm_topic_arn" {
  description = "Secondary region SNS topic ARN for alarms."
  value       = module.secondary.alarm_topic_arn
}

output "global_alarm_topic_arn" {
  description = "Global SNS topic ARN for CloudFront, WAF, Route 53, and public canary alarms."
  value       = module.global.alarm_topic_arn
}

output "primary_rds_endpoint" {
  description = "Primary Aurora MySQL writer endpoint."
  value       = module.primary.rds_endpoint
}

output "primary_rds_reader_endpoint" {
  description = "Primary Aurora MySQL reader endpoint."
  value       = module.primary.rds_reader_endpoint
}

output "secondary_rds_endpoint" {
  description = "Secondary Aurora MySQL cluster endpoint. It becomes writable only after Aurora Global Database failover."
  value       = module.secondary.rds_endpoint
}

output "secondary_rds_reader_endpoint" {
  description = "Secondary Aurora MySQL reader endpoint."
  value       = module.secondary.rds_reader_endpoint
}

output "rds_secret_arn" {
  description = "Secrets Manager secret ARN containing Aurora MySQL connection details."
  value       = aws_secretsmanager_secret.rds_primary.arn
}

output "primary_dashboard_name" {
  description = "Primary region CloudWatch dashboard name."
  value       = module.primary.dashboard_name
}

output "secondary_dashboard_name" {
  description = "Secondary region CloudWatch dashboard name."
  value       = module.secondary.dashboard_name
}

output "global_dashboard_name" {
  description = "Global CloudWatch dashboard name for CloudFront, WAF, Route 53, and public canary health."
  value       = module.global.dashboard_name
}
