data "aws_secretsmanager_random_password" "aurora_master" {
  provider = aws.primary

  password_length = 32

  exclude_characters         = "\"@/\\"
  require_each_included_type = true
}

resource "aws_secretsmanager_secret" "rds_primary" {
  provider                = aws.primary
  name                    = "${local.primary_rds_identifier}-credentials"
  description             = "Aurora MySQL credentials for Client Tracker."
  recovery_window_in_days = 0

  tags = merge(local.primary_tags, {
    Name = "${local.primary_rds_identifier}-credentials"
  })
}

resource "aws_secretsmanager_secret_version" "rds_primary" {
  provider  = aws.primary
  secret_id = aws_secretsmanager_secret.rds_primary.id

  secret_string_wo = jsonencode({
    username = var.aurora_master_username
    password = data.aws_secretsmanager_random_password.aurora_master.random_password
    engine   = "aurora-mysql"
    dbname   = var.aurora_database_name
    port     = 3306
  })

  secret_string_wo_version = 1
}
