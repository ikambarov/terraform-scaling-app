resource "aws_rds_global_cluster" "mysql_global" {
  provider                     = aws.primary
  global_cluster_identifier    = local.aurora_global_cluster_identifier
  source_db_cluster_identifier = module.primary.rds_cluster_arn
  deletion_protection          = var.aurora_deletion_protection
  force_destroy                = !var.aurora_deletion_protection

  tags = merge(local.global_tags, {
    Name = local.aurora_global_cluster_identifier
  })

  depends_on = [
    module.primary
  ]
}
