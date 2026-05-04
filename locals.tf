locals {
  common_tags = {
    Application = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  resource_prefix = "${var.name}-${var.environment}"
  rds_identifier  = replace("${local.resource_prefix}-aurora-mysql", "_", "-")
  canary_name     = substr(replace(local.resource_prefix, "_", "-"), 0, 21)
  health_url      = "http://${var.domain_name}/"
  az_count        = min(3, length(data.aws_availability_zones.available.names))
}
