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
  description = "CIDR blocks for the two public subnets."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDR blocks must be provided."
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
  description = "Fully qualified DNS name to point at the EC2 Elastic IP."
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
