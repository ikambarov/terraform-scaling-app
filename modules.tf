module "primary" {
  source = "./modules/regional_stack"

  providers = {
    aws = aws.primary
  }

  region_role     = "primary"
  region          = var.primary_region
  primary_region  = var.primary_region
  name            = var.name
  environment     = var.environment
  resource_prefix = local.primary_resource_prefix
  elb_prefix      = local.primary_elb_prefix
  rds_identifier  = local.primary_rds_identifier
  canary_name     = local.primary_canary_name
  tags            = local.primary_tags

  vpc_cidr                = var.primary_vpc_cidr
  public_subnet_cidrs     = var.primary_public_subnet_cidrs
  private_subnet_cidrs    = var.primary_private_subnet_cidrs
  availability_zone_names = data.aws_availability_zones.primary.names
  enable_transit_gateway  = var.enable_transit_gateway
  transit_gateway_route_cidr_blocks = (
    var.enable_transit_gateway ? [var.secondary_vpc_cidr] : []
  )

  instance_type             = var.instance_type
  ami_id                    = var.primary_ami_id
  key_pair_name             = var.primary_key_pair_name
  iam_instance_profile_name = aws_iam_instance_profile.ec2.name
  app_repo_url              = var.app_repo_url
  app_repo_branch           = var.app_repo_branch
  user_data_template_path   = "${path.module}/user_data.sh.tftpl"
  root_volume_size          = var.root_volume_size

  alb_deletion_protection = var.alb_deletion_protection
  alb_health_check_path   = var.alb_health_check_path

  asg_min_size                  = var.primary_asg_min_size
  asg_max_size                  = var.primary_asg_max_size
  asg_desired_capacity          = var.primary_asg_desired_capacity
  asg_health_check_grace_period = var.asg_health_check_grace_period
  asg_cpu_target_value          = var.asg_cpu_target_value

  alarm_email                       = var.alarm_email
  log_retention_days                = var.log_retention_days
  cpu_alarm_threshold               = var.cpu_alarm_threshold
  memory_alarm_threshold            = var.memory_alarm_threshold
  disk_alarm_threshold              = var.disk_alarm_threshold
  network_in_alarm_threshold        = var.network_in_alarm_threshold
  network_out_alarm_threshold       = var.network_out_alarm_threshold
  alb_response_time_alarm_threshold = var.alb_response_time_alarm_threshold

  is_primary_db_region                     = true
  aurora_database_name                     = var.aurora_database_name
  aurora_master_username                   = var.aurora_master_username
  aurora_master_password                   = data.aws_secretsmanager_random_password.aurora_master.random_password
  aurora_master_password_version           = 1
  aurora_engine_version                    = var.aurora_engine_version
  aurora_instance_class                    = var.aurora_instance_class
  aurora_parameter_group_family            = var.aurora_parameter_group_family
  aurora_backup_retention_days             = var.aurora_backup_retention_days
  aurora_deletion_protection               = var.aurora_deletion_protection
  aurora_enabled_cloudwatch_logs_exports   = var.aurora_enabled_cloudwatch_logs_exports
  aurora_performance_insights_enabled      = var.aurora_performance_insights_enabled
  aurora_cpu_alarm_threshold               = var.aurora_cpu_alarm_threshold
  aurora_volume_bytes_used_alarm_threshold = var.aurora_volume_bytes_used_alarm_threshold
  aurora_database_connections_alarm_threshold = (
    var.aurora_database_connections_alarm_threshold
  )
  rds_enhanced_monitoring_role_arn = aws_iam_role.rds_enhanced_monitoring.arn

  db_secret_region = var.primary_region
  db_secret_arn    = aws_secretsmanager_secret.rds_primary.arn
  canary_zip_file  = data.archive_file.canary.output_path

  bootstrap_dependency_ids = [
    aws_iam_role_policy_attachment.cloudwatch_agent.id,
    aws_iam_role_policy_attachment.ssm_managed_instance.id,
    aws_iam_role_policy.ec2_db_secret.id,
    aws_secretsmanager_secret_version.rds_primary.id
  ]

  rds_dependency_ids = [
    aws_iam_role_policy_attachment.rds_enhanced_monitoring.id
  ]

}

module "secondary" {
  source = "./modules/regional_stack"

  providers = {
    aws = aws.secondary
  }

  region_role     = "secondary"
  region          = var.secondary_region
  primary_region  = var.primary_region
  name            = var.name
  environment     = var.environment
  resource_prefix = local.secondary_resource_prefix
  elb_prefix      = local.secondary_elb_prefix
  rds_identifier  = local.secondary_rds_identifier
  canary_name     = local.secondary_canary_name
  tags            = local.secondary_tags

  vpc_cidr                = var.secondary_vpc_cidr
  public_subnet_cidrs     = var.secondary_public_subnet_cidrs
  private_subnet_cidrs    = var.secondary_private_subnet_cidrs
  availability_zone_names = data.aws_availability_zones.secondary.names
  enable_transit_gateway  = var.enable_transit_gateway
  transit_gateway_route_cidr_blocks = (
    var.enable_transit_gateway ? [var.primary_vpc_cidr] : []
  )

  instance_type             = var.instance_type
  ami_id                    = var.secondary_ami_id
  key_pair_name             = var.secondary_key_pair_name
  iam_instance_profile_name = aws_iam_instance_profile.ec2.name
  app_repo_url              = var.app_repo_url
  app_repo_branch           = var.app_repo_branch
  user_data_template_path   = "${path.module}/user_data.sh.tftpl"
  root_volume_size          = var.root_volume_size

  alb_deletion_protection = var.alb_deletion_protection
  alb_health_check_path   = var.alb_health_check_path

  asg_min_size                  = var.secondary_asg_min_size
  asg_max_size                  = var.secondary_asg_max_size
  asg_desired_capacity          = var.secondary_asg_desired_capacity
  asg_health_check_grace_period = var.asg_health_check_grace_period
  asg_cpu_target_value          = var.asg_cpu_target_value

  alarm_email                       = var.alarm_email
  log_retention_days                = var.log_retention_days
  cpu_alarm_threshold               = var.cpu_alarm_threshold
  memory_alarm_threshold            = var.memory_alarm_threshold
  disk_alarm_threshold              = var.disk_alarm_threshold
  network_in_alarm_threshold        = var.network_in_alarm_threshold
  network_out_alarm_threshold       = var.network_out_alarm_threshold
  alb_response_time_alarm_threshold = var.alb_response_time_alarm_threshold

  is_primary_db_region                     = false
  aurora_global_cluster_identifier         = aws_rds_global_cluster.mysql_global.id
  aurora_database_name                     = var.aurora_database_name
  aurora_master_username                   = var.aurora_master_username
  rds_kms_key_id                           = data.aws_kms_alias.secondary_rds.target_key_arn
  aurora_engine_version                    = var.aurora_engine_version
  aurora_instance_class                    = var.aurora_instance_class
  aurora_parameter_group_family            = var.aurora_parameter_group_family
  aurora_backup_retention_days             = var.aurora_backup_retention_days
  aurora_deletion_protection               = var.aurora_deletion_protection
  aurora_enabled_cloudwatch_logs_exports   = var.aurora_enabled_cloudwatch_logs_exports
  aurora_performance_insights_enabled      = var.aurora_performance_insights_enabled
  aurora_cpu_alarm_threshold               = var.aurora_cpu_alarm_threshold
  aurora_volume_bytes_used_alarm_threshold = var.aurora_volume_bytes_used_alarm_threshold
  aurora_database_connections_alarm_threshold = (
    var.aurora_database_connections_alarm_threshold
  )
  rds_enhanced_monitoring_role_arn = aws_iam_role.rds_enhanced_monitoring.arn

  db_secret_region = var.primary_region
  db_secret_arn    = aws_secretsmanager_secret.rds_primary.arn
  canary_zip_file  = data.archive_file.canary.output_path

  bootstrap_dependency_ids = [
    aws_iam_role_policy_attachment.cloudwatch_agent.id,
    aws_iam_role_policy_attachment.ssm_managed_instance.id,
    aws_iam_role_policy.ec2_db_secret.id,
    aws_secretsmanager_secret_version.rds_primary.id
  ]

  rds_dependency_ids = [
    aws_iam_role_policy_attachment.rds_enhanced_monitoring.id
  ]

  depends_on = [
    module.primary,
    aws_rds_global_cluster.mysql_global
  ]
}

module "global" {
  source = "./modules/global_stack"

  providers = {
    aws = aws.global
  }

  global_resource_prefix = local.global_resource_prefix
  global_tags            = local.global_tags
  hosted_zone_id         = var.hosted_zone_id
  domain_name            = var.domain_name
  origin_domain_name     = local.origin_domain_name
  health_url             = local.health_url
  cloudfront_origin_id   = local.cloudfront_origin_id

  cloudfront_price_class                      = var.cloudfront_price_class
  cloudfront_origin_protocol_policy           = var.cloudfront_origin_protocol_policy
  cloudfront_4xx_error_rate_alarm_threshold   = var.cloudfront_4xx_error_rate_alarm_threshold
  cloudfront_5xx_error_rate_alarm_threshold   = var.cloudfront_5xx_error_rate_alarm_threshold
  cloudfront_total_error_rate_alarm_threshold = var.cloudfront_total_error_rate_alarm_threshold
  waf_rate_limit                              = var.waf_rate_limit
  waf_blocked_requests_alarm_threshold        = var.waf_blocked_requests_alarm_threshold
  waf_rule_blocked_requests_alarm_threshold   = var.waf_rule_blocked_requests_alarm_threshold
  alarm_email                                 = var.alarm_email
  global_canary_name                          = local.global_canary_name
  canary_zip_file                             = data.archive_file.canary.output_path
  primary_region                              = var.primary_region
  secondary_region                            = var.secondary_region
  primary_alb_dns_name                        = module.primary.alb_dns_name
  primary_alb_zone_id                         = module.primary.alb_zone_id
  secondary_alb_dns_name                      = module.secondary.alb_dns_name
  secondary_alb_zone_id                       = module.secondary.alb_zone_id

  depends_on = [
    module.secondary
  ]
}
