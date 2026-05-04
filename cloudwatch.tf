resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.name}/${var.environment}/app"
  retention_in_days = var.log_retention_days

  tags = local.common_tags
}

resource "aws_cloudwatch_log_metric_filter" "django_errors" {
  name           = "${local.resource_prefix}-django-errors"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "?ERROR ?CRITICAL ?Traceback ?Exception"

  metric_transformation {
    name      = "DjangoErrors"
    namespace = "ClientTracker/${var.environment}"
    value     = "1"
  }

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_log_metric_filter" "http_500_errors" {
  name           = "${local.resource_prefix}-http-500-errors"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "?500 ?status=500 ?HTTPStatus=500"

  metric_transformation {
    name      = "Http500Errors"
    namespace = "ClientTracker/${var.environment}"
    value     = "1"
  }

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${local.resource_prefix}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = var.cpu_alarm_threshold
  alarm_description   = "EC2 CPU utilization is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = local.common_tags

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "memory_high" {
  alarm_name          = "${local.resource_prefix}-memory-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "mem_used_percent"
  namespace           = "CWAgent"
  period              = 300
  statistic           = "Average"
  threshold           = var.memory_alarm_threshold
  alarm_description   = "EC2 memory utilization is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = local.common_tags

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "disk_high" {
  alarm_name          = "${local.resource_prefix}-disk-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "disk_used_percent"
  namespace           = "CWAgent"
  period              = 300
  statistic           = "Average"
  threshold           = var.disk_alarm_threshold
  alarm_description   = "EC2 root disk utilization is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "missing"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = local.common_tags

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "django_errors" {
  alarm_name          = "${local.resource_prefix}-django-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "DjangoErrors"
  namespace           = "ClientTracker/${var.environment}"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Django error patterns were found in app logs."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  tags = local.common_tags

  depends_on = [
    aws_cloudwatch_log_metric_filter.django_errors,
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "http_500_errors" {
  alarm_name          = "${local.resource_prefix}-http-500-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "Http500Errors"
  namespace           = "ClientTracker/${var.environment}"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "HTTP 500 patterns were found in app logs."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  tags = local.common_tags

  depends_on = [
    aws_cloudwatch_log_metric_filter.http_500_errors,
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "network_in_high" {
  alarm_name          = "${local.resource_prefix}-network-in-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "NetworkIn"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Sum"
  threshold           = var.network_in_alarm_threshold
  alarm_description   = "EC2 NetworkIn is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = local.common_tags

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "network_out_high" {
  alarm_name          = "${local.resource_prefix}-network-out-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "NetworkOut"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Sum"
  threshold           = var.network_out_alarm_threshold
  alarm_description   = "EC2 NetworkOut is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = local.common_tags

  depends_on = [
    aws_instance.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "canary_failed" {
  alarm_name          = "${local.resource_prefix}-canary-failed"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "SuccessPercent"
  namespace           = "CloudWatchSynthetics"
  period              = 300
  statistic           = "Average"
  threshold           = 100
  alarm_description   = "Synthetics canary success dropped below 100%."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "breaching"

  dimensions = {
    CanaryName = aws_synthetics_canary.app.name
  }

  tags = local.common_tags

  depends_on = [
    aws_synthetics_canary.app
  ]
}

resource "aws_cloudwatch_metric_alarm" "rds_cpu_high" {
  alarm_name          = "${local.resource_prefix}-rds-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = var.rds_cpu_alarm_threshold
  alarm_description   = "RDS CPU utilization is high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.mysql.id
  }

  tags = local.common_tags

  depends_on = [
    aws_db_instance.mysql
  ]
}

resource "aws_cloudwatch_metric_alarm" "rds_free_storage_low" {
  alarm_name          = "${local.resource_prefix}-rds-free-storage-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = var.rds_free_storage_alarm_threshold
  alarm_description   = "RDS free storage is low."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.mysql.id
  }

  tags = local.common_tags

  depends_on = [
    aws_db_instance.mysql
  ]
}

resource "aws_cloudwatch_metric_alarm" "rds_connections_high" {
  alarm_name          = "${local.resource_prefix}-rds-connections-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = var.rds_database_connections_alarm_threshold
  alarm_description   = "RDS database connections are high."
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
  treat_missing_data  = "notBreaching"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.mysql.id
  }

  tags = local.common_tags

  depends_on = [
    aws_db_instance.mysql
  ]
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${local.resource_prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "EC2 CPU and Network"
          region = var.aws_region
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.app.id],
            [".", "NetworkIn", ".", "."],
            [".", "NetworkOut", ".", "."]
          ]
          stat   = "Average"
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
          title  = "Memory and Disk"
          region = var.aws_region
          metrics = [
            ["CWAgent", "mem_used_percent", "InstanceId", aws_instance.app.id],
            ["CWAgent", "disk_used_percent", "InstanceId", aws_instance.app.id]
          ]
          stat   = "Average"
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
          title  = "Application Errors"
          region = var.aws_region
          metrics = [
            ["ClientTracker/${var.environment}", "DjangoErrors"],
            [".", "Http500Errors"]
          ]
          stat   = "Sum"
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
          title  = "Canary Success"
          region = var.aws_region
          metrics = [
            ["CloudWatchSynthetics", "SuccessPercent", "CanaryName", aws_synthetics_canary.app.name],
            [".", "Duration", ".", "."]
          ]
          stat   = "Average"
          period = 300
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 12
        width  = 24
        height = 6
        properties = {
          title  = "Recent App Errors"
          region = var.aws_region
          query  = "SOURCE '${aws_cloudwatch_log_group.app.name}' | fields @timestamp, @message | filter @message like /ERROR|CRITICAL|Traceback|Exception|500/ | sort @timestamp desc | limit 50"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6
        properties = {
          title  = "RDS CPU and Connections"
          region = var.aws_region
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_db_instance.mysql.id],
            [".", "DatabaseConnections", ".", "."]
          ]
          stat   = "Average"
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 18
        width  = 12
        height = 6
        properties = {
          title  = "RDS Storage and Latency"
          region = var.aws_region
          metrics = [
            ["AWS/RDS", "FreeStorageSpace", "DBInstanceIdentifier", aws_db_instance.mysql.id],
            [".", "ReadLatency", ".", "."],
            [".", "WriteLatency", ".", "."]
          ]
          stat   = "Average"
          period = 300
        }
      }
    ]
  })

  depends_on = [
    aws_cloudwatch_log_metric_filter.django_errors,
    aws_cloudwatch_log_metric_filter.http_500_errors,
    aws_db_instance.mysql,
    aws_instance.app,
    aws_synthetics_canary.app
  ]
}
