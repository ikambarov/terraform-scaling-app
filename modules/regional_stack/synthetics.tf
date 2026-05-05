resource "aws_s3_bucket" "canary_artifacts" {
  bucket_prefix = "${replace(var.resource_prefix, "_", "-")}-canary-"
  force_destroy = true

  tags = var.tags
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

resource "aws_synthetics_canary" "app" {
  name                 = var.canary_name
  artifact_s3_location = "s3://${aws_s3_bucket.canary_artifacts.id}/"
  execution_role_arn   = aws_iam_role.synthetics.arn
  handler              = "index.handler"
  zip_file             = var.canary_zip_file
  runtime_version      = "syn-nodejs-puppeteer-15.0"
  start_canary         = true

  run_config {
    timeout_in_seconds = 60

    environment_variables = {
      TARGET_URL = "http://${aws_lb.app.dns_name}${var.alb_health_check_path}"
    }
  }

  vpc_config {
    security_group_ids = [aws_security_group.canary.id]
    subnet_ids         = module.vpc.private_subnets
  }

  schedule {
    expression = "rate(5 minutes)"
  }

  success_retention_period = 31
  failure_retention_period = 31

  depends_on = [
    aws_autoscaling_group.app,
    aws_lb_listener.http,
    aws_security_group.canary,
    aws_iam_role_policy.synthetics,
    aws_iam_role_policy_attachment.synthetics_vpc_access,
    aws_s3_bucket_public_access_block.canary_artifacts,
    aws_s3_bucket_server_side_encryption_configuration.canary_artifacts
  ]

  tags = var.tags
}
