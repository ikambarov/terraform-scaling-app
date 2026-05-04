resource "aws_db_subnet_group" "mysql" {
  name       = "${local.resource_prefix}-aurora-mysql"
  subnet_ids = module.vpc.private_subnets

  tags = merge(local.common_tags, {
    Name = "${local.resource_prefix}-aurora-mysql"
  })
}

resource "aws_security_group" "rds" {
  name        = "${local.resource_prefix}-rds"
  description = "MySQL access from the app security group"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "MySQL from app"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${local.resource_prefix}-rds"
  })
}

resource "aws_iam_role" "rds_enhanced_monitoring" {
  name = "${local.resource_prefix}-rds-monitoring"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "rds_enhanced_monitoring" {
  role       = aws_iam_role.rds_enhanced_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_cloudwatch_log_group" "rds" {
  for_each = toset(var.aurora_enabled_cloudwatch_logs_exports)

  name              = "/aws/rds/cluster/${local.rds_identifier}/${each.key}"
  retention_in_days = var.log_retention_days

  tags = local.common_tags
}

resource "aws_db_parameter_group" "mysql" {
  name   = "${local.rds_identifier}-params"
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
    name  = "log_output"
    value = "FILE"
  }

  tags = local.common_tags
}

resource "aws_rds_cluster" "mysql" {
  cluster_identifier = local.rds_identifier

  engine            = "aurora-mysql"
  engine_version    = var.aurora_engine_version
  storage_encrypted = true

  database_name               = var.aurora_database_name
  master_username             = var.aurora_master_username
  manage_master_user_password = true
  port                        = 3306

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

  tags = merge(local.common_tags, {
    Name = local.rds_identifier
  })
}

resource "aws_rds_cluster_instance" "mysql_writer" {
  identifier         = "${local.rds_identifier}-writer"
  cluster_identifier = aws_rds_cluster.mysql.id

  engine         = aws_rds_cluster.mysql.engine
  engine_version = aws_rds_cluster.mysql.engine_version
  instance_class = var.aurora_instance_class

  db_subnet_group_name    = aws_db_subnet_group.mysql.name
  db_parameter_group_name = aws_db_parameter_group.mysql.name
  publicly_accessible     = false
  promotion_tier          = 0

  monitoring_interval          = 60
  monitoring_role_arn          = aws_iam_role.rds_enhanced_monitoring.arn
  performance_insights_enabled = var.aurora_performance_insights_enabled

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  depends_on = [
    aws_iam_role_policy_attachment.rds_enhanced_monitoring
  ]

  tags = merge(local.common_tags, {
    Name = "${local.rds_identifier}-writer"
  })
}

resource "aws_rds_cluster_instance" "mysql_reader" {
  identifier         = "${local.rds_identifier}-reader"
  cluster_identifier = aws_rds_cluster.mysql.id

  engine         = aws_rds_cluster.mysql.engine
  engine_version = aws_rds_cluster.mysql.engine_version
  instance_class = var.aurora_instance_class

  db_subnet_group_name    = aws_db_subnet_group.mysql.name
  db_parameter_group_name = aws_db_parameter_group.mysql.name
  publicly_accessible     = false
  promotion_tier          = 1

  monitoring_interval          = 60
  monitoring_role_arn          = aws_iam_role.rds_enhanced_monitoring.arn
  performance_insights_enabled = var.aurora_performance_insights_enabled

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  depends_on = [
    aws_iam_role_policy_attachment.rds_enhanced_monitoring,
    aws_rds_cluster_instance.mysql_writer
  ]

  tags = merge(local.common_tags, {
    Name = "${local.rds_identifier}-reader"
  })
}
