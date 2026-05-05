resource "aws_cloudwatch_metric_alarm" "cloudfront_4xx_error_rate_high" {
  alarm_name          = "${var.global_resource_prefix}-cloudfront-4xx-error-rate-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "4xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = var.cloudfront_4xx_error_rate_alarm_threshold
  alarm_description   = "CloudFront 4xx error rate is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.app.id
    Region         = "Global"
  }

  tags = var.global_tags
}

resource "aws_cloudwatch_metric_alarm" "cloudfront_5xx_error_rate_high" {
  alarm_name          = "${var.global_resource_prefix}-cloudfront-5xx-error-rate-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "5xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = var.cloudfront_5xx_error_rate_alarm_threshold
  alarm_description   = "CloudFront 5xx error rate is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.app.id
    Region         = "Global"
  }

  tags = var.global_tags
}

resource "aws_cloudwatch_metric_alarm" "cloudfront_total_error_rate_high" {
  alarm_name          = "${var.global_resource_prefix}-cloudfront-total-error-rate-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TotalErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = var.cloudfront_total_error_rate_alarm_threshold
  alarm_description   = "CloudFront total error rate is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    DistributionId = aws_cloudfront_distribution.app.id
    Region         = "Global"
  }

  tags = var.global_tags
}

resource "aws_cloudwatch_metric_alarm" "waf_blocked_requests_high" {
  alarm_name          = "${var.global_resource_prefix}-waf-blocked-requests-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "BlockedRequests"
  namespace           = "AWS/WAFV2"
  period              = 300
  statistic           = "Sum"
  threshold           = var.waf_blocked_requests_alarm_threshold
  alarm_description   = "AWS WAF blocked requests are high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    Region = "CloudFront"
    Rule   = "ALL"
    WebACL = aws_wafv2_web_acl.cloudfront.name
  }

  tags = var.global_tags
}

resource "aws_cloudwatch_metric_alarm" "waf_rule_blocked_requests_high" {
  for_each = toset([
    "AWSManagedRulesCommonRuleSet",
    "AWSManagedRulesKnownBadInputsRuleSet",
    "AWSManagedRulesSQLiRuleSet",
    "RateLimit"
  ])

  alarm_name          = "${var.global_resource_prefix}-waf-${each.key}-blocked-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "BlockedRequests"
  namespace           = "AWS/WAFV2"
  period              = 300
  statistic           = "Sum"
  threshold           = var.waf_rule_blocked_requests_alarm_threshold
  alarm_description   = "AWS WAF ${each.key} blocked requests are high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    Region = "CloudFront"
    Rule   = each.key
    WebACL = aws_wafv2_web_acl.cloudfront.name
  }

  tags = var.global_tags
}

resource "aws_cloudwatch_metric_alarm" "canary_failed" {
  alarm_name          = "${var.global_resource_prefix}-canary-failed"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "SuccessPercent"
  namespace           = "CloudWatchSynthetics"
  period              = 300
  statistic           = "Average"
  threshold           = 100
  alarm_description   = "Public app path canary success dropped below 100%."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "breaching"

  dimensions = {
    CanaryName = aws_synthetics_canary.app.name
  }

  tags = var.global_tags
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.global_resource_prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "CloudFront Requests and Error Rates"
          region = "us-east-1"
          metrics = [
            ["AWS/CloudFront", "Requests", "DistributionId", aws_cloudfront_distribution.app.id, "Region", "Global", { stat = "Sum", label = "Requests" }],
            [".", "4xxErrorRate", ".", ".", ".", ".", { stat = "Average", label = "4xx error rate" }],
            [".", "5xxErrorRate", ".", ".", ".", ".", { stat = "Average", label = "5xx error rate" }],
            [".", "TotalErrorRate", ".", ".", ".", ".", { stat = "Average", label = "Total error rate" }]
          ]
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "CloudFront Traffic Volume"
          region = "us-east-1"
          metrics = [
            ["AWS/CloudFront", "BytesDownloaded", "DistributionId", aws_cloudfront_distribution.app.id, "Region", "Global", { stat = "Sum", label = "Bytes downloaded" }],
            [".", "BytesUploaded", ".", ".", ".", ".", { stat = "Sum", label = "Bytes uploaded" }]
          ]
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "WAF Allowed and Blocked Requests"
          region = "us-east-1"
          metrics = [
            ["AWS/WAFV2", "AllowedRequests", "WebACL", aws_wafv2_web_acl.cloudfront.name, "Rule", "ALL", "Region", "CloudFront", { stat = "Sum", label = "Allowed" }],
            [".", "BlockedRequests", ".", ".", ".", ".", ".", ".", { stat = "Sum", label = "Blocked" }]
          ]
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "WAF Rule Blocks"
          region = "us-east-1"
          metrics = [
            ["AWS/WAFV2", "BlockedRequests", "WebACL", aws_wafv2_web_acl.cloudfront.name, "Rule", "AWSManagedRulesCommonRuleSet", "Region", "CloudFront", { stat = "Sum", label = "Common" }],
            [".", ".", ".", ".", ".", "AWSManagedRulesKnownBadInputsRuleSet", ".", ".", { stat = "Sum", label = "Bad inputs" }],
            [".", ".", ".", ".", ".", "AWSManagedRulesSQLiRuleSet", ".", ".", { stat = "Sum", label = "SQLi" }],
            [".", ".", ".", ".", ".", "RateLimit", ".", ".", { stat = "Sum", label = "Rate limit" }]
          ]
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6
        properties = {
          title  = "Public Domain Canary"
          region = "us-east-1"
          metrics = [
            ["CloudWatchSynthetics", "SuccessPercent", "CanaryName", aws_synthetics_canary.app.name],
            [".", "Duration", ".", "."]
          ]
          stat   = "Average"
          period = 300
        }
      }
    ]
  })

  depends_on = [
    aws_cloudfront_distribution.app,
    aws_synthetics_canary.app,
    aws_wafv2_web_acl.cloudfront,
    aws_route53_record.origin_primary,
    aws_route53_record.origin_secondary
  ]
}
