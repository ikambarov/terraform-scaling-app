# Terraform Scaling App

Terraform configuration for deploying the Client Tracker Django application on AWS with a multi-region application stack, Aurora MySQL Global Database, CloudFront, AWS WAF, Route 53 failover, CloudWatch monitoring, SNS email alerts, Secrets Manager, and AWS Synthetics canaries.

![HA Deployment with Aurora](attachments/step5-2.png)

## What This Deploys

- Route 53 application record pointing to CloudFront
- CloudFront distribution with HTTPS viewer redirects
- AWS WAF web ACL attached to CloudFront
- AWS Shield protection through CloudFront
- Global CloudWatch alarms for CloudFront, WAF, and the public canary
- Global Synthetics canary that tests the public app URL
- Route 53 failover records for `origin.<domain>` pointing to the primary and secondary regional ALBs
- Primary-region VPC with public and private subnets across up to three Availability Zones
- Secondary-region VPC with public and private subnets across up to three Availability Zones
- Application Load Balancer and Auto Scaling Group in each region
- CloudWatch Agent installation through EC2 user data
- CloudWatch log groups for application logs in both regions
- CloudWatch metric filters for Django errors in both regions
- CloudWatch alarms for CPU, memory, disk, network, application errors, ALB health, Aurora health, and canary failures
- AWS Synthetics canaries that check each regional ALB every 5 minutes
- S3 buckets for regional and global Synthetics canary artifacts
- CloudWatch dashboards for infrastructure, app, and canary health in both regions
- Aurora MySQL Global Database with one primary writer region and one secondary read-only cluster
- Secrets Manager secret containing Aurora MySQL connection details
- SNS topics and email subscriptions for regional and global alarm notifications

## Required Variables

These variables do not have defaults and must be supplied:

| Variable | Description |
| --- | --- |
| `primary_key_pair_name` | Existing EC2 key pair name in the primary region. |
| `secondary_key_pair_name` | Existing EC2 key pair name in the secondary region. |
| `hosted_zone_id` | Route 53 hosted zone ID where the app DNS record is created. |
| `domain_name` | Fully qualified domain name for the app, for example `app.example.com`. |
| `alarm_email` | Email address subscribed to SNS alarm notifications. |

## Example `terraform.tfvars`

`terraform.tfvars` is ignored by Git because it can contain account-specific values. Create it locally:

```hcl
primary_key_pair_name   = "my-existing-keypair"
secondary_key_pair_name = "my-existing-keypair"
hosted_zone_id          = "Z1234567890ABC"
domain_name             = "app.example.com"
alarm_email             = "alerts@example.com"
```

## Common Optional Variables

| Variable | Default | Description |
| --- | --- | --- |
| `primary_region` | `us-east-1` | AWS region to deploy into. |
| `secondary_region` | `us-west-2` | AWS region for the warm standby app stack and Aurora secondary cluster. |
| `name` | `client-tracker` | Application/resource name prefix. |
| `environment` | `prod` | Environment name used in names and tags. |
| `primary_vpc_cidr` | `10.20.0.0/16` | VPC CIDR block. |
| `primary_public_subnet_cidrs` | `["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]` | CIDR blocks for public subnets. The deployment uses up to three depending on regional AZ availability. |
| `primary_private_subnet_cidrs` | `["10.20.11.0/24", "10.20.12.0/24", "10.20.13.0/24"]` | CIDR blocks for private subnets. The deployment uses up to three depending on regional AZ availability. |
| `secondary_vpc_cidr` | `10.30.0.0/16` | VPC CIDR block for the secondary region. |
| `secondary_public_subnet_cidrs` | `["10.30.1.0/24", "10.30.2.0/24", "10.30.3.0/24"]` | Public subnet CIDRs for the secondary region. |
| `secondary_private_subnet_cidrs` | `["10.30.11.0/24", "10.30.12.0/24", "10.30.13.0/24"]` | Private subnet CIDRs for the secondary region. |
| `instance_type` | `t3.micro` | EC2 instance type. |
| `primary_ami_id` | empty | Optional custom AMI for the primary launch template. If empty, latest Amazon Linux 2023 x86_64 AMI is used. |
| `secondary_ami_id` | empty | Optional custom AMI for the secondary launch template. If empty, latest Amazon Linux 2023 x86_64 AMI is used. |
| `origin_domain_name` | empty | Origin hostname used by CloudFront. If empty, `origin.<domain_name>` is used. |
| `app_repo_url` | `https://github.com/ikambarov/client_tracker.git` | Git repo cloned onto the EC2 instance. |
| `app_repo_branch` | `master` | Git branch to deploy. |
| `root_volume_size` | `20` | Root EBS volume size in GiB. |
| `alb_deletion_protection` | `false` | Whether deletion protection is enabled for each ALB. |
| `alb_health_check_path` | `/` | HTTP path used by the ALB target group health check. |
| `primary_asg_min_size` | `2` | Minimum number of EC2 instances in the primary Auto Scaling Group. |
| `primary_asg_max_size` | `4` | Maximum number of EC2 instances in the primary Auto Scaling Group. |
| `primary_asg_desired_capacity` | `2` | Desired number of EC2 instances in the primary Auto Scaling Group. |
| `asg_health_check_grace_period` | `300` | Seconds Auto Scaling waits before checking instance health after launch. |
| `asg_cpu_target_value` | `60` | Average ASG CPU utilization target for target-tracking scaling. |
| `secondary_asg_min_size` | `2` | Minimum number of EC2 instances in the secondary region Auto Scaling Group. |
| `secondary_asg_max_size` | `4` | Maximum number of EC2 instances in the secondary region Auto Scaling Group. |
| `secondary_asg_desired_capacity` | `2` | Desired number of EC2 instances in the secondary region Auto Scaling Group. |
| `log_retention_days` | `30` | CloudWatch log retention in days. |
| `cloudfront_price_class` | `PriceClass_100` | CloudFront price class. |
| `cloudfront_origin_protocol_policy` | `http-only` | Protocol policy CloudFront uses to connect to `origin.<domain>`. |
| `cloudfront_4xx_error_rate_alarm_threshold` | `20` | CloudFront 4xx error rate alarm threshold percentage. |
| `cloudfront_5xx_error_rate_alarm_threshold` | `5` | CloudFront 5xx error rate alarm threshold percentage. |
| `cloudfront_total_error_rate_alarm_threshold` | `10` | CloudFront total error rate alarm threshold percentage. |
| `waf_rate_limit` | `2000` | Requests per 5-minute window from one IP before WAF blocks traffic. |
| `waf_blocked_requests_alarm_threshold` | `1000` | Blocked WAF requests alarm threshold per 5-minute period. |
| `waf_rule_blocked_requests_alarm_threshold` | `100` | Blocked WAF requests alarm threshold per rule per 5-minute period. |
| `aurora_database_name` | `client_tracker` | Initial Aurora MySQL database name. |
| `aurora_master_username` | `clienttracker` | Aurora MySQL master username stored in Secrets Manager. |
| `aurora_engine_version` | `null` | Optional Aurora MySQL engine version. When null, AWS chooses the regional default. |
| `aurora_instance_class` | `db.r6g.large` | Aurora instance class used for both the writer and reader. |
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
| `primary_asg_name` | Primary region Auto Scaling Group name for the app instances. |
| `secondary_asg_name` | Secondary region Auto Scaling Group name for the app instances. |
| `primary_alb_dns_name` | Primary region Application Load Balancer DNS name. |
| `secondary_alb_dns_name` | Secondary region Application Load Balancer DNS name. |
| `cloudfront_distribution_domain_name` | CloudFront distribution domain name. |
| `cloudfront_distribution_id` | CloudFront distribution ID. |
| `origin_domain_name` | CloudFront origin DNS name with Route 53 failover records. |
| `app_url` | Application URL built from `domain_name`. |
| `primary_alarm_topic_arn` | Primary region SNS topic ARN used by alarms. |
| `secondary_alarm_topic_arn` | Secondary region SNS topic ARN used by alarms. |
| `global_alarm_topic_arn` | Global SNS topic ARN used by CloudFront, WAF, Route 53, and public canary alarms. |
| `primary_rds_endpoint` | Primary Aurora MySQL writer endpoint. |
| `primary_rds_reader_endpoint` | Primary Aurora MySQL reader endpoint. |
| `secondary_rds_endpoint` | Secondary Aurora MySQL endpoint. It becomes writable only after Aurora Global Database failover. |
| `secondary_rds_reader_endpoint` | Secondary Aurora MySQL reader endpoint backed by two secondary reader instances. The first reader uses promotion tier `0`; the second reader uses promotion tier `1`. |
| `rds_secret_arn` | Shared Secrets Manager secret ARN containing Aurora MySQL connection details. |
| `primary_dashboard_name` | Primary region CloudWatch dashboard name. |
| `secondary_dashboard_name` | Secondary region CloudWatch dashboard name. |
| `global_dashboard_name` | Global CloudWatch dashboard name. |
