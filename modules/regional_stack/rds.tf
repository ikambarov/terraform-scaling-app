resource "aws_cloudwatch_log_group" "rds" {
  for_each = toset(var.aurora_enabled_cloudwatch_logs_exports)

  name              = "/aws/rds/cluster/${var.rds_identifier}/${each.key}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

resource "aws_db_subnet_group" "mysql" {
  name       = "${var.resource_prefix}-aurora-mysql"
  subnet_ids = module.vpc.private_subnets

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-aurora-mysql"
  })
}

resource "aws_db_parameter_group" "mysql" {
  name   = "${var.rds_identifier}-params"
  family = var.aurora_parameter_group_family

  parameter {
    name  = "slow_query_log"
    value = "1"
  }

  parameter {
    name  = "long_query_time"
    value = "2"
  }

  parameter {
    apply_method = "pending-reboot"
    name         = "log_output"
    value        = "FILE"
  }

  tags = var.tags
}

resource "aws_rds_cluster" "mysql" {
  cluster_identifier = var.rds_identifier

  engine            = "aurora-mysql"
  engine_version    = var.aurora_engine_version
  storage_encrypted = true

  global_cluster_identifier = var.is_primary_db_region ? null : var.aurora_global_cluster_identifier
  source_region             = var.is_primary_db_region ? null : var.primary_region
  kms_key_id                = var.is_primary_db_region ? null : data.aws_kms_alias.rds[0].target_key_arn

  database_name              = var.is_primary_db_region ? var.aurora_database_name : null
  master_username            = var.is_primary_db_region ? var.aurora_master_username : null
  master_password_wo         = var.is_primary_db_region ? var.aurora_master_password : null
  master_password_wo_version = var.is_primary_db_region ? var.aurora_master_password_version : null
  port                       = 3306

  db_subnet_group_name   = aws_db_subnet_group.mysql.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  backup_retention_period = var.aurora_backup_retention_days
  deletion_protection     = var.aurora_deletion_protection
  skip_final_snapshot     = true

  enabled_cloudwatch_logs_exports = var.aurora_enabled_cloudwatch_logs_exports

  copy_tags_to_snapshot = true

  depends_on = [
    aws_cloudwatch_log_group.rds
  ]

  tags = merge(var.tags, {
    Name = var.rds_identifier
  })

  lifecycle {
    ignore_changes = [
      global_cluster_identifier,
      replication_source_identifier
    ]
  }
}

resource "aws_rds_cluster_instance" "writer" {
  count = var.is_primary_db_region ? 1 : 0

  identifier         = "${var.rds_identifier}-writer"
  cluster_identifier = aws_rds_cluster.mysql.id

  engine         = aws_rds_cluster.mysql.engine
  engine_version = aws_rds_cluster.mysql.engine_version
  instance_class = var.aurora_instance_class

  db_subnet_group_name    = aws_db_subnet_group.mysql.name
  db_parameter_group_name = aws_db_parameter_group.mysql.name
  publicly_accessible     = false
  promotion_tier          = 0

  monitoring_interval          = 60
  monitoring_role_arn          = var.rds_enhanced_monitoring_role_arn
  performance_insights_enabled = var.aurora_performance_insights_enabled

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  apply_immediately          = true

  tags = merge(var.tags, {
    Name = "${var.rds_identifier}-writer"
  })

  depends_on = [
    terraform_data.rds_dependencies
  ]
}

resource "aws_rds_cluster_instance" "reader" {
  identifier         = "${var.rds_identifier}-reader"
  cluster_identifier = aws_rds_cluster.mysql.id

  engine         = aws_rds_cluster.mysql.engine
  engine_version = aws_rds_cluster.mysql.engine_version
  instance_class = var.aurora_instance_class

  db_subnet_group_name    = aws_db_subnet_group.mysql.name
  db_parameter_group_name = aws_db_parameter_group.mysql.name
  publicly_accessible     = false
  promotion_tier          = var.is_primary_db_region ? 1 : 0

  monitoring_interval          = 60
  monitoring_role_arn          = var.rds_enhanced_monitoring_role_arn
  performance_insights_enabled = var.aurora_performance_insights_enabled

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  apply_immediately          = true

  depends_on = [
    terraform_data.rds_dependencies,
    aws_rds_cluster_instance.writer
  ]

  tags = merge(var.tags, {
    Name = "${var.rds_identifier}-reader"
  })
}

resource "aws_rds_cluster_instance" "reader_2" {
  count = var.is_primary_db_region ? 0 : 1

  identifier         = "${var.rds_identifier}-reader-2"
  cluster_identifier = aws_rds_cluster.mysql.id

  engine         = aws_rds_cluster.mysql.engine
  engine_version = aws_rds_cluster.mysql.engine_version
  instance_class = var.aurora_instance_class

  db_subnet_group_name    = aws_db_subnet_group.mysql.name
  db_parameter_group_name = aws_db_parameter_group.mysql.name
  publicly_accessible     = false
  promotion_tier          = 1

  monitoring_interval          = 60
  monitoring_role_arn          = var.rds_enhanced_monitoring_role_arn
  performance_insights_enabled = var.aurora_performance_insights_enabled

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  apply_immediately          = true

  tags = merge(var.tags, {
    Name = "${var.rds_identifier}-reader-2"
  })

  depends_on = [
    terraform_data.rds_dependencies
  ]
}
