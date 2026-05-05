locals {
  base_tags = {
    Application = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
    Project     = var.name
    CostCenter  = "4564534"
    Owner       = "DevOps"
  }

  primary_tags   = merge(local.base_tags, { Region = "primary" })
  secondary_tags = merge(local.base_tags, { Region = "secondary" })
  global_tags    = merge(local.base_tags, { Region = "global" })

  primary_resource_prefix          = "${var.name}-${var.environment}-primary"
  secondary_resource_prefix        = "${var.name}-${var.environment}-secondary"
  global_resource_prefix           = "${var.name}-${var.environment}-global"
  primary_elb_prefix               = substr(replace("${var.name}-${var.environment}-pri", "_", "-"), 0, 28)
  secondary_elb_prefix             = substr(replace("${var.name}-${var.environment}-sec", "_", "-"), 0, 28)
  primary_rds_identifier           = replace("${local.primary_resource_prefix}-aurora-mysql", "_", "-")
  secondary_rds_identifier         = replace("${local.secondary_resource_prefix}-aurora-mysql", "_", "-")
  aurora_global_cluster_identifier = replace("${local.global_resource_prefix}-aurora-mysql", "_", "-")
  primary_canary_name              = substr(replace(local.primary_resource_prefix, "_", "-"), 0, 21)
  secondary_canary_name            = substr(replace(local.secondary_resource_prefix, "_", "-"), 0, 21)
  global_canary_name               = substr(replace(local.global_resource_prefix, "_", "-"), 0, 21)
  health_url                       = "https://${var.domain_name}/"
  origin_domain_name               = var.origin_domain_name != "" ? var.origin_domain_name : "origin.${var.domain_name}"
  cloudfront_origin_id             = "${local.global_resource_prefix}-origin"
}
