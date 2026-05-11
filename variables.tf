variable "primary_region" {
  description = "AWS region for the primary application stack and Aurora writer cluster."
  type        = string
  default     = "us-east-1"
}

variable "secondary_region" {
  description = "AWS region for the warm standby application and Aurora secondary cluster."
  type        = string
  default     = "us-west-2"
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

variable "primary_vpc_cidr" {
  description = "CIDR block for the primary region VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "primary_public_subnet_cidrs" {
  description = "CIDR blocks for primary region public subnets. Provide at least two; the deployment uses up to three depending on regional AZ availability."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]

  validation {
    condition     = length(var.primary_public_subnet_cidrs) >= 2
    error_message = "At least two primary public subnet CIDR blocks must be provided."
  }
}

variable "primary_private_subnet_cidrs" {
  description = "CIDR blocks for primary region private subnets. Provide at least two; the deployment uses up to three depending on regional AZ availability."
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24", "10.20.13.0/24"]

  validation {
    condition     = length(var.primary_private_subnet_cidrs) >= 2
    error_message = "At least two primary private subnet CIDR blocks must be provided."
  }
}

variable "secondary_vpc_cidr" {
  description = "CIDR block for the secondary region VPC."
  type        = string
  default     = "10.30.0.0/16"
}

variable "secondary_public_subnet_cidrs" {
  description = "CIDR blocks for secondary region public subnets. Provide at least two; the deployment uses up to three depending on regional AZ availability."
  type        = list(string)
  default     = ["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]

  validation {
    condition     = length(var.secondary_public_subnet_cidrs) >= 2
    error_message = "At least two secondary public subnet CIDR blocks must be provided."
  }
}

variable "secondary_private_subnet_cidrs" {
  description = "CIDR blocks for secondary region private subnets. Provide at least two; the deployment uses up to three depending on regional AZ availability."
  type        = list(string)
  default     = ["10.30.11.0/24", "10.30.12.0/24", "10.30.13.0/24"]

  validation {
    condition     = length(var.secondary_private_subnet_cidrs) >= 2
    error_message = "At least two secondary private subnet CIDR blocks must be provided."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "primary_ami_id" {
  description = "Optional AMI ID for the primary region. If empty, latest Amazon Linux 2023 x86_64 AMI is used."
  type        = string
  default     = ""
}

variable "secondary_ami_id" {
  description = "Optional AMI ID for the secondary region. If empty, latest Amazon Linux 2023 x86_64 AMI is used."
  type        = string
  default     = ""
}

variable "primary_key_pair_name" {
  description = "Existing EC2 key pair name in the primary region."
  type        = string
}

variable "secondary_key_pair_name" {
  description = "Existing EC2 key pair name in the secondary region."
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID for the domain."
  type        = string
}

variable "domain_name" {
  description = "Fully qualified DNS name for the CloudFront distribution."
  type        = string
}

variable "origin_domain_name" {
  description = "Origin DNS name used by CloudFront. If empty, origin.<domain_name> is used."
  type        = string
  default     = ""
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

variable "primary_asg_min_size" {
  description = "Minimum number of EC2 instances in the primary region Auto Scaling Group."
  type        = number
  default     = 2
}

variable "primary_asg_max_size" {
  description = "Maximum number of EC2 instances in the primary region Auto Scaling Group."
  type        = number
  default     = 4
}

variable "primary_asg_desired_capacity" {
  description = "Desired number of EC2 instances in the primary region Auto Scaling Group."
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

variable "secondary_asg_min_size" {
  description = "Minimum number of EC2 instances in the secondary region Auto Scaling Group."
  type        = number
  default     = 2
}

variable "secondary_asg_max_size" {
  description = "Maximum number of EC2 instances in the secondary region Auto Scaling Group."
  type        = number
  default     = 4
}

variable "secondary_asg_desired_capacity" {
  description = "Desired number of EC2 instances in the secondary region Auto Scaling Group."
  type        = number
  default     = 2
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

variable "cloudfront_price_class" {
  description = "CloudFront price class."
  type        = string
  default     = "PriceClass_100"
}

variable "cloudfront_origin_protocol_policy" {
  description = "Protocol policy CloudFront uses to connect to the origin failover DNS name."
  type        = string
  default     = "http-only"
}

variable "cloudfront_4xx_error_rate_alarm_threshold" {
  description = "CloudFront 4xx error rate percentage threshold."
  type        = number
  default     = 20
}

variable "cloudfront_5xx_error_rate_alarm_threshold" {
  description = "CloudFront 5xx error rate percentage threshold."
  type        = number
  default     = 5
}

variable "cloudfront_total_error_rate_alarm_threshold" {
  description = "CloudFront total error rate percentage threshold."
  type        = number
  default     = 10
}

variable "waf_rate_limit" {
  description = "Maximum requests per 5-minute window from one IP before WAF rate limiting blocks traffic."
  type        = number
  default     = 2000
}

variable "waf_blocked_requests_alarm_threshold" {
  description = "Blocked WAF requests threshold per 5-minute period."
  type        = number
  default     = 1000
}

variable "waf_rule_blocked_requests_alarm_threshold" {
  description = "Blocked WAF requests threshold per managed or custom rule per 5-minute period."
  type        = number
  default     = 100
}

variable "route53_health_check_failure_threshold" {
  description = "Number of failed Route 53 health checks before an origin is considered unhealthy."
  type        = number
  default     = 3
}

variable "route53_health_check_request_interval" {
  description = "Route 53 health check interval in seconds. Valid values are 10 or 30."
  type        = number
  default     = 30
}

variable "enable_transit_gateway" {
  description = "Whether to connect regional VPCs with Transit Gateway peering."
  type        = bool
  default     = true
}

variable "aurora_database_name" {
  description = "Initial Aurora MySQL database name."
  type        = string
  default     = "client_tracker"
}

variable "aurora_master_username" {
  description = "Aurora MySQL master username stored in Secrets Manager."
  type        = string
  default     = "clienttracker"
}

variable "aurora_engine_version" {
  description = "Optional Aurora MySQL engine version. Set to null to use the AWS default for the region."
  type        = string
  default     = null
}

variable "aurora_instance_class" {
  description = "Aurora DB instance class used for both the writer and reader."
  type        = string
  default     = "db.r6g.large"
}

variable "aurora_parameter_group_family" {
  description = "Aurora MySQL DB parameter group family."
  type        = string
  default     = "aurora-mysql8.0"
}

variable "aurora_backup_retention_days" {
  description = "Aurora automated backup retention in days."
  type        = number
  default     = 7
}

variable "aurora_deletion_protection" {
  description = "Whether deletion protection is enabled for the Aurora cluster."
  type        = bool
  default     = false
}

variable "aurora_enabled_cloudwatch_logs_exports" {
  description = "Aurora MySQL log types exported to CloudWatch Logs."
  type        = list(string)
  default     = ["error", "slowquery"]
}

variable "aurora_performance_insights_enabled" {
  description = "Whether Performance Insights is enabled for the Aurora writer and reader. Not every instance class supports it."
  type        = bool
  default     = false
}

variable "aurora_cpu_alarm_threshold" {
  description = "Aurora DB instance CPU utilization percentage threshold."
  type        = number
  default     = 80
}

variable "aurora_volume_bytes_used_alarm_threshold" {
  description = "Aurora cluster volume bytes used alarm threshold. Aurora storage auto-scales, so this is mainly a cost-growth signal."
  type        = number
  default     = 107374182400
}

variable "aurora_database_connections_alarm_threshold" {
  description = "Aurora DB instance connection count alarm threshold."
  type        = number
  default     = 80
}
