# Terraform Scaling App

Terraform configuration for deploying the Client Tracker Django application on AWS with a public EC2 instance, Route 53 DNS, CloudWatch monitoring, logging, SNS email alerts, and an AWS Synthetics canary.

![Single EC2 Deployment](attachments/step1.png)

## What This Deploys

- A dedicated VPC
- EC2 instance running Amazon Linux
- Route 53 `A` record pointing the domain to the Elastic IP
- CloudWatch Agent installation through EC2 user data
- CloudWatch log group for application logs
- CloudWatch metric filters for Django errors
- CloudWatch alarms for CPU, memory, disk, network, application errors, and canary failures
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
| `public_subnet_cidrs` | `["10.20.1.0/24", "10.20.2.0/24"]` | CIDR blocks for the two public subnets. |
| `instance_type` | `t3.micro` | EC2 instance type. |
| `ami_id` | empty | Optional custom AMI. If empty, latest Amazon Linux 2023 x86_64 AMI is used. |
| `app_repo_url` | `https://github.com/ikambarov/client_tracker.git` | Git repo cloned onto the EC2 instance. |
| `app_repo_branch` | `master` | Git branch to deploy. |
| `root_volume_size` | `20` | Root EBS volume size in GiB. |
| `log_retention_days` | `30` | CloudWatch log retention in days. |
| `cpu_alarm_threshold` | `80` | CPU alarm threshold percentage. |
| `memory_alarm_threshold` | `80` | Memory alarm threshold percentage. |
| `disk_alarm_threshold` | `80` | Disk alarm threshold percentage. |
| `network_in_alarm_threshold` | `500000000` | NetworkIn alarm threshold in bytes per 5-minute period. |
| `network_out_alarm_threshold` | `500000000` | NetworkOut alarm threshold in bytes per 5-minute period. |

## Outputs

| Output | Description |
| --- | --- |
| `instance_id` | EC2 instance ID. |
| `instance_public_ip` | Elastic IP attached to the EC2 instance. |
| `app_url` | Application URL built from `domain_name`. |
| `alarm_topic_arn` | SNS topic ARN used by alarms. |
| `dashboard_name` | CloudWatch dashboard name. |
