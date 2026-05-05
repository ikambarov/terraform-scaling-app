resource "aws_route53_record" "origin_primary" {
  zone_id = var.hosted_zone_id
  name    = var.origin_domain_name
  type    = "A"

  set_identifier = "${var.primary_region}-primary"

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = var.primary_alb_dns_name
    zone_id                = var.primary_alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "origin_secondary" {
  zone_id = var.hosted_zone_id
  name    = var.origin_domain_name
  type    = "A"

  set_identifier = "${var.secondary_region}-secondary"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = var.secondary_alb_dns_name
    zone_id                = var.secondary_alb_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "app" {
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.app.domain_name
    zone_id                = aws_cloudfront_distribution.app.hosted_zone_id
    evaluate_target_health = false
  }
}
