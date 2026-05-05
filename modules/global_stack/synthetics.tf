resource "aws_s3_bucket" "canary_artifacts" {
  bucket_prefix = "${replace(var.global_resource_prefix, "_", "-")}-canary-"
  force_destroy = true

  tags = var.global_tags
}

resource "aws_s3_bucket_public_access_block" "canary_artifacts" {
  bucket                  = aws_s3_bucket.canary_artifacts.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "canary_artifacts" {
  bucket = aws_s3_bucket.canary_artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_iam_role" "synthetics" {
  name = "${var.global_resource_prefix}-synthetics"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = [
            "lambda.amazonaws.com",
            "synthetics.amazonaws.com"
          ]
        }
      }
    ]
  })

  tags = var.global_tags
}

resource "aws_iam_role_policy" "synthetics" {
  name = "${var.global_resource_prefix}-synthetics"
  role = aws_iam_role.synthetics.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation"
        ]
        Resource = [
          aws_s3_bucket.canary_artifacts.arn,
          "${aws_s3_bucket.canary_artifacts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:us-east-1:${data.aws_caller_identity.this.account_id}:log-group:/aws/lambda/cwsyn-${var.global_canary_name}-*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "CloudWatchSynthetics"
          }
        }
      }
    ]
  })
}

resource "aws_synthetics_canary" "app" {
  name                 = var.global_canary_name
  artifact_s3_location = "s3://${aws_s3_bucket.canary_artifacts.id}/"
  execution_role_arn   = aws_iam_role.synthetics.arn
  handler              = "index.handler"
  zip_file             = var.canary_zip_file
  runtime_version      = "syn-nodejs-puppeteer-15.0"
  start_canary         = true

  run_config {
    timeout_in_seconds = 60

    environment_variables = {
      TARGET_URL = var.health_url
    }
  }

  schedule {
    expression = "rate(5 minutes)"
  }

  success_retention_period = 31
  failure_retention_period = 31

  depends_on = [
    aws_cloudfront_distribution.app,
    aws_iam_role_policy.synthetics,
    aws_route53_record.app,
    aws_s3_bucket_public_access_block.canary_artifacts,
    aws_s3_bucket_server_side_encryption_configuration.canary_artifacts
  ]

  tags = var.global_tags
}
