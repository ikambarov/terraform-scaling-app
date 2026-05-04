# Terraform Scaling App

Terraform configuration for deploying the Client Tracker Django application on AWS with Application Load Balancer, Auto Scaling Group, Aurora MySQL, Route 53 DNS, CloudWatch monitoring, logging, SNS email alerts, Secrets Manager, and an AWS Synthetics canary.

![HA Deployment with Aurora](attachments/step4.png)

## What This Deploys

- A dedicated VPC
- Application Load Balancer
- Auto Scaling Group
- Aurora MySQL cluster with one Writer and one Reader
- RDS-managed Secrets Manager secret
- Route 53
- CloudWatch Agent installation through EC2 user data
- CloudWatch log group for application logs
- CloudWatch metric filters for Django errors
- CloudWatch alarms for CPU, memory, disk, network, application errors, Aurora health, and canary failures
- SNS topic and email subscription for alarm notifications
- CloudWatch dashboard for infrastructure, app, and canary health
- S3 bucket for Synthetics canary artifacts
- AWS Synthetics canary that checks the app URL every 5 minutes

## Required Variables

These variables do not have defaults and must be supplied:

| Variable | Description |
| --- | --- |
| `key_pair_name` | Existing EC2 key pair name used for SSH access. |
| `hosted_zone_id` | Route 53 hosted zone ID where the app DNS record is created. |
| `domain_name` | Fully qualified domain name for the app, for example `app.example.com`. |
| `alarm_email` | Email address subscribed to SNS alarm notifications. |

## Example `terraform.tfvars`

`terraform.tfvars` is ignored by Git because it can contain account-specific values. Create it locally:

```hcl
key_pair_name  = "my-existing-keypair"
hosted_zone_id = "Z1234567890ABC"
domain_name    = "app.example.com"
alarm_email    = "alerts@example.com"
```

## Common Optional Variables

| Variable | Default | Description |
| --- | --- | --- |
| `aws_region` | `us-east-1` | AWS region to deploy into. |
| `name` | `client-tracker` | Application/resource name prefix. |
| `environment` | `prod` | Environment name used in names and tags. |
| `vpc_cidr` | `10.20.0.0/16` | VPC CIDR block. |
| `public_subnet_cidrs` | `["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]` | CIDR blocks for public subnets. The deployment uses up to three depending on regional AZ availability. |
| `private_subnet_cidrs` | `["10.20.11.0/24", "10.20.12.0/24", "10.20.13.0/24"]` | CIDR blocks for private subnets. The deployment uses up to three depending on regional AZ availability. |
| `instance_type` | `t3.micro` | EC2 instance type. |
| `ami_id` | empty | Optional custom AMI for the launch template. If empty, latest Amazon Linux 2023 x86_64 AMI is used. |
| `app_repo_url` | `https://github.com/ikambarov/client_tracker.git` | Git repo cloned onto the EC2 instance. |
| `app_repo_branch` | `master` | Git branch to deploy. |
| `root_volume_size` | `20` | Root EBS volume size in GiB. |
| `alb_deletion_protection` | `false` | Whether deletion protection is enabled for the ALB. |
| `alb_health_check_path` | `/` | HTTP path used by the ALB target group health check. |
| `asg_min_size` | `2` | Minimum number of EC2 instances in the Auto Scaling Group. |
| `asg_max_size` | `4` | Maximum number of EC2 instances in the Auto Scaling Group. |
| `asg_desired_capacity` | `2` | Desired number of EC2 instances in the Auto Scaling Group. |
| `asg_health_check_grace_period` | `300` | Seconds Auto Scaling waits before checking instance health after launch. |
| `asg_cpu_target_value` | `60` | Average ASG CPU utilization target for target-tracking scaling. |
| `log_retention_days` | `30` | CloudWatch log retention in days. |
| `aurora_database_name` | `client_tracker` | Initial Aurora MySQL database name. |
| `aurora_master_username` | `clienttracker` | Aurora MySQL master username stored in Secrets Manager. |
| `aurora_engine_version` | `null` | Optional Aurora MySQL engine version. When null, AWS chooses the regional default. |
| `aurora_instance_class` | `db.t4g.medium` | Aurora instance class used for both the writer and reader. |
| `aurora_parameter_group_family` | `aurora-mysql8.0` | Aurora MySQL DB parameter group family. |
| `aurora_backup_retention_days` | `7` | Aurora automated backup retention in days. |
| `aurora_deletion_protection` | `false` | Whether deletion protection is enabled for the Aurora cluster. |
| `aurora_enabled_cloudwatch_logs_exports` | `["error", "slowquery"]` | Aurora MySQL logs exported to CloudWatch Logs. |
| `aurora_performance_insights_enabled` | `false` | Whether Performance Insights is enabled. Not every instance class supports it. |
| `cpu_alarm_threshold` | `80` | CPU alarm threshold percentage. |
| `memory_alarm_threshold` | `80` | Memory alarm threshold percentage. |
| `disk_alarm_threshold` | `80` | Disk alarm threshold percentage. |
| `network_in_alarm_threshold` | `500000000` | NetworkIn alarm threshold in bytes per 5-minute period. |
| `network_out_alarm_threshold` | `500000000` | NetworkOut alarm threshold in bytes per 5-minute period. |
| `alb_response_time_alarm_threshold` | `2` | ALB target response time alarm threshold in seconds. |
| `aurora_cpu_alarm_threshold` | `80` | Aurora writer and reader CPU alarm threshold percentage. |
| `aurora_volume_bytes_used_alarm_threshold` | `107374182400` | Aurora cluster volume usage alarm threshold in bytes. Aurora storage auto-scales, so this is mainly a cost-growth signal. |
| `aurora_database_connections_alarm_threshold` | `80` | Aurora writer and reader connection count alarm threshold. |

## Outputs

| Output | Description |
| --- | --- |
| `asg_name` | Auto Scaling Group name for the app instances. |
| `alb_dns_name` | Application Load Balancer DNS name. |
| `app_url` | Application URL built from `domain_name`. |
| `alarm_topic_arn` | SNS topic ARN used by alarms. |
| `rds_endpoint` | Aurora MySQL writer endpoint. |
| `rds_reader_endpoint` | Aurora MySQL reader endpoint. |
| `rds_secret_arn` | Secrets Manager secret ARN containing Aurora MySQL connection details. |
| `dashboard_name` | CloudWatch dashboard name. |
