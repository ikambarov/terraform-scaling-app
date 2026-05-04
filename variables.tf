variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Name prefix for resources."
  type        = string
  default     = "client-tracker"
}

variable "environment" {
  description = "Environment name used for tags and names."
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the dedicated VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets. Provide at least two; the deployment uses up to three depending on regional AZ availability."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "At least two public subnet CIDR blocks must be provided."
  }
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets. Provide at least two; the deployment uses up to three depending on regional AZ availability."
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24", "10.20.13.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) >= 2
    error_message = "At least two private subnet CIDR blocks must be provided."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Optional AMI ID. If empty, latest Amazon Linux 2023 x86_64 AMI is used."
  type        = string
  default     = ""
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name."
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID for the domain."
  type        = string
}

variable "domain_name" {
  description = "Fully qualified DNS name to point at the application load balancer."
  type        = string
}

variable "alarm_email" {
  description = "Email address subscribed to CloudWatch alarms."
  type        = string
}

variable "app_repo_url" {
  description = "Git repository URL for the Django app."
  type        = string
  default     = "https://github.com/ikambarov/client_tracker.git"
}

variable "app_repo_branch" {
  description = "Git branch for the Django app."
  type        = string
  default     = "master"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}

variable "alb_deletion_protection" {
  description = "Whether deletion protection is enabled for the application load balancer."
  type        = bool
  default     = false
}

variable "alb_health_check_path" {
  description = "HTTP path used by the ALB target group health check."
  type        = string
  default     = "/"
}

variable "asg_min_size" {
  description = "Minimum number of EC2 instances in the Auto Scaling Group."
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of EC2 instances in the Auto Scaling Group."
  type        = number
  default     = 4
}

variable "asg_desired_capacity" {
  description = "Desired number of EC2 instances in the Auto Scaling Group."
  type        = number
  default     = 2
}

variable "asg_health_check_grace_period" {
  description = "Seconds Auto Scaling waits before checking instance health after launch."
  type        = number
  default     = 300
}

variable "asg_cpu_target_value" {
  description = "Average ASG CPU utilization target for target-tracking scaling."
  type        = number
  default     = 60
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 30
}

variable "cpu_alarm_threshold" {
  description = "CPU utilization percentage threshold."
  type        = number
  default     = 80
}

variable "memory_alarm_threshold" {
  description = "Memory used percentage threshold."
  type        = number
  default     = 80
}

variable "disk_alarm_threshold" {
  description = "Disk used percentage threshold."
  type        = number
  default     = 80
}

variable "network_in_alarm_threshold" {
  description = "NetworkIn threshold in bytes for one 5-minute period."
  type        = number
  default     = 500000000
}

variable "network_out_alarm_threshold" {
  description = "NetworkOut threshold in bytes for one 5-minute period."
  type        = number
  default     = 500000000
}

variable "alb_response_time_alarm_threshold" {
  description = "ALB target response time alarm threshold in seconds."
  type        = number
  default     = 2
}

variable "rds_database_name" {
  description = "Initial MySQL database name."
  type        = string
  default     = "client_tracker"
}

variable "rds_master_username" {
  description = "MySQL master username stored in Secrets Manager."
  type        = string
  default     = "clienttracker"
}

variable "rds_engine_version" {
  description = "MySQL engine version."
  type        = string
  default     = "8.0"
}

variable "rds_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "rds_multi_az" {
  description = "Whether the RDS instance is deployed with a standby in another Availability Zone."
  type        = bool
  default     = true
}

variable "rds_parameter_group_family" {
  description = "RDS MySQL parameter group family."
  type        = string
  default     = "mysql8.0"
}

variable "rds_allocated_storage" {
  description = "Initial RDS allocated storage in GiB."
  type        = number
  default     = 20
}

variable "rds_max_allocated_storage" {
  description = "Maximum RDS autoscaled storage in GiB."
  type        = number
  default     = 100
}

variable "rds_backup_retention_days" {
  description = "RDS automated backup retention in days."
  type        = number
  default     = 7
}

variable "rds_deletion_protection" {
  description = "Whether deletion protection is enabled for the RDS instance."
  type        = bool
  default     = false
}

variable "rds_enabled_cloudwatch_logs_exports" {
  description = "RDS MySQL log types exported to CloudWatch Logs."
  type        = list(string)
  default     = ["error", "slowquery"]
}

variable "rds_performance_insights_enabled" {
  description = "Whether Performance Insights is enabled for the RDS instance. Not every instance class supports it."
  type        = bool
  default     = false
}

variable "rds_cpu_alarm_threshold" {
  description = "RDS CPU utilization percentage threshold."
  type        = number
  default     = 80
}

variable "rds_free_storage_alarm_threshold" {
  description = "RDS free storage alarm threshold in bytes."
  type        = number
  default     = 2147483648
}

variable "rds_database_connections_alarm_threshold" {
  description = "RDS database connections alarm threshold."
  type        = number
  default     = 80
}
