variable "region_role" {
  description = "Regional role label, such as primary or secondary."
  type        = string
}

variable "region" {
  description = "AWS region for this regional stack."
  type        = string
}

variable "primary_region" {
  description = "Primary AWS region for Aurora Global Database source_region."
  type        = string
}

variable "name" {
  description = "Application name."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "resource_prefix" {
  description = "Regional resource prefix."
  type        = string
}

variable "elb_prefix" {
  description = "Short regional prefix for ALB resources with AWS length limits."
  type        = string
}

variable "rds_identifier" {
  description = "Regional Aurora cluster identifier."
  type        = string
}

variable "canary_name" {
  description = "Regional Synthetics canary name."
  type        = string
}

variable "tags" {
  description = "Tags applied to regional resources."
  type        = map(string)
}

variable "vpc_cidr" {
  description = "Regional VPC CIDR."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Regional public subnet CIDRs."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Regional private subnet CIDRs."
  type        = list(string)
}

variable "availability_zone_names" {
  description = "Available AZ names for this regional stack."
  type        = list(string)
}

variable "enable_transit_gateway" {
  description = "Whether to create a regional Transit Gateway and attach this VPC."
  type        = bool
  default     = false
}

variable "transit_gateway_route_cidr_blocks" {
  description = "Remote CIDR blocks routed from private subnets through the regional Transit Gateway."
  type        = list(string)
  default     = []
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "ami_id" {
  description = "Optional AMI ID. Latest Amazon Linux 2023 is used when empty."
  type        = string
}

variable "key_pair_name" {
  description = "EC2 key pair name."
  type        = string
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile name for app EC2 instances."
  type        = string
}

variable "app_repo_url" {
  description = "Client Tracker app repository URL."
  type        = string
}

variable "app_repo_branch" {
  description = "Client Tracker app repository branch."
  type        = string
}

variable "user_data_template_path" {
  description = "Path to the EC2 user data template."
  type        = string
}

variable "root_volume_size" {
  description = "EC2 root volume size in GiB."
  type        = number
}

variable "alb_deletion_protection" {
  description = "Whether ALB deletion protection is enabled."
  type        = bool
}

variable "alb_health_check_path" {
  description = "ALB target group health check path."
  type        = string
}

variable "asg_min_size" {
  description = "ASG minimum size."
  type        = number
}

variable "asg_max_size" {
  description = "ASG maximum size."
  type        = number
}

variable "asg_desired_capacity" {
  description = "ASG desired capacity."
  type        = number
}

variable "asg_health_check_grace_period" {
  description = "ASG health check grace period in seconds."
  type        = number
}

variable "asg_cpu_target_value" {
  description = "Target-tracking CPU value."
  type        = number
}

variable "alarm_email" {
  description = "Email address subscribed to regional alarms."
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
}

variable "cpu_alarm_threshold" {
  type = number
}

variable "memory_alarm_threshold" {
  type = number
}

variable "disk_alarm_threshold" {
  type = number
}

variable "network_in_alarm_threshold" {
  type = number
}

variable "network_out_alarm_threshold" {
  type = number
}

variable "alb_response_time_alarm_threshold" {
  type = number
}

variable "is_primary_db_region" {
  description = "Whether this regional stack owns the Aurora writer cluster."
  type        = bool
}

variable "aurora_global_cluster_identifier" {
  description = "Aurora Global Cluster identifier for secondary regional clusters."
  type        = string
  default     = null
}

variable "aurora_database_name" {
  type = string
}

variable "aurora_master_username" {
  type = string
}

variable "aurora_master_password" {
  description = "Aurora master password for the primary cluster."
  type        = string
  sensitive   = true
  default     = null
}

variable "aurora_master_password_version" {
  description = "Write-only Aurora password version for the primary cluster."
  type        = number
  default     = null
}

variable "rds_kms_key_id" {
  description = "KMS key ARN used by non-primary Aurora clusters."
  type        = string
  default     = null
}

variable "aurora_engine_version" {
  type = string
}

variable "aurora_instance_class" {
  type = string
}

variable "aurora_parameter_group_family" {
  type = string
}

variable "aurora_backup_retention_days" {
  type = number
}

variable "aurora_deletion_protection" {
  type = bool
}

variable "aurora_enabled_cloudwatch_logs_exports" {
  type = list(string)
}

variable "aurora_performance_insights_enabled" {
  type = bool
}

variable "aurora_cpu_alarm_threshold" {
  type = number
}

variable "aurora_volume_bytes_used_alarm_threshold" {
  type = number
}

variable "aurora_database_connections_alarm_threshold" {
  type = number
}

variable "rds_enhanced_monitoring_role_arn" {
  description = "IAM role ARN used by RDS enhanced monitoring."
  type        = string
}

variable "db_secret_region" {
  description = "Region where the shared DB secret is stored."
  type        = string
}

variable "db_secret_arn" {
  description = "Shared Secrets Manager secret ARN for DB credentials."
  type        = string
}

variable "canary_zip_file" {
  description = "Path to the canary zip file."
  type        = string
}

variable "bootstrap_dependency_ids" {
  description = "Dependency IDs that must exist before app instances bootstrap."
  type        = list(string)
  default     = []
}

variable "rds_dependency_ids" {
  description = "Dependency IDs that must exist before RDS instances are created."
  type        = list(string)
  default     = []
}
