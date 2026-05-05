variable "global_resource_prefix" {
  description = "Global resource prefix."
  type        = string
}

variable "global_tags" {
  description = "Tags applied to global resources."
  type        = map(string)
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID."
  type        = string
}

variable "domain_name" {
  description = "Public application domain name."
  type        = string
}

variable "origin_domain_name" {
  description = "Origin DNS name used by CloudFront."
  type        = string
}

variable "health_url" {
  description = "Public health URL for the global canary."
  type        = string
}

variable "cloudfront_origin_id" {
  description = "CloudFront origin ID."
  type        = string
}

variable "cloudfront_price_class" {
  description = "CloudFront price class."
  type        = string
}

variable "cloudfront_origin_protocol_policy" {
  description = "CloudFront origin protocol policy."
  type        = string
}

variable "cloudfront_4xx_error_rate_alarm_threshold" {
  type = number
}

variable "cloudfront_5xx_error_rate_alarm_threshold" {
  type = number
}

variable "cloudfront_total_error_rate_alarm_threshold" {
  type = number
}

variable "waf_rate_limit" {
  type = number
}

variable "waf_blocked_requests_alarm_threshold" {
  type = number
}

variable "waf_rule_blocked_requests_alarm_threshold" {
  type = number
}

variable "alarm_email" {
  description = "Email address subscribed to global alarms."
  type        = string
}

variable "global_canary_name" {
  description = "Global canary name."
  type        = string
}

variable "canary_zip_file" {
  description = "Path to canary zip file."
  type        = string
}

variable "primary_region" {
  description = "Primary region name for Route 53 set identifier."
  type        = string
}

variable "secondary_region" {
  description = "Secondary region name for Route 53 set identifier."
  type        = string
}

variable "primary_alb_dns_name" {
  description = "Primary ALB DNS name."
  type        = string
}

variable "primary_alb_zone_id" {
  description = "Primary ALB Route 53 zone ID."
  type        = string
}

variable "secondary_alb_dns_name" {
  description = "Secondary ALB DNS name."
  type        = string
}

variable "secondary_alb_zone_id" {
  description = "Secondary ALB Route 53 zone ID."
  type        = string
}
