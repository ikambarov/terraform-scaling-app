locals {
  common_tags = {
    Application = var.name
    Environment = var.environment
    ManagedBy   = "terraform"
  }

  resource_prefix = "${var.name}-${var.environment}"
  canary_name     = substr(replace(local.resource_prefix, "_", "-"), 0, 21)
  health_url      = "http://${var.domain_name}/"
}
