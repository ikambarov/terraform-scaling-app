resource "aws_launch_template" "app" {
  name_prefix   = "${var.resource_prefix}-app-"
  image_id      = var.ami_id != "" ? var.ami_id : data.aws_ami.amazon_linux_2023[0].id
  instance_type = var.instance_type
  key_name      = var.key_pair_name

  iam_instance_profile {
    name = var.iam_instance_profile_name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.app.id]
  }

  user_data = base64encode(templatefile(var.user_data_template_path, {
    app_repo_url     = var.app_repo_url
    app_repo_branch  = var.app_repo_branch
    aws_region       = var.region
    app_log_group    = aws_cloudwatch_log_group.app.name
    db_secret_region = var.db_secret_region
    db_secret_arn    = var.db_secret_arn
    db_host          = aws_rds_cluster.mysql.endpoint
    db_reader_host   = aws_rds_cluster.mysql.reader_endpoint
    db_port          = aws_rds_cluster.mysql.port
    db_name          = var.aurora_database_name
    db_username      = var.aurora_master_username
  }))

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = var.root_volume_size
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.tags, {
      Name = "${var.resource_prefix}-app"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.tags, {
      Name = "${var.resource_prefix}-app"
    })
  }

  depends_on = [
    terraform_data.bootstrap_dependencies,
    aws_rds_cluster_instance.reader,
    aws_rds_cluster_instance.reader_2
  ]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "app" {
  name                      = "${var.resource_prefix}-app"
  min_size                  = var.asg_min_size
  max_size                  = var.asg_max_size
  desired_capacity          = var.asg_desired_capacity
  health_check_grace_period = var.asg_health_check_grace_period
  health_check_type         = "ELB"
  target_group_arns         = [aws_lb_target_group.app.arn]
  vpc_zone_identifier       = module.vpc.private_subnets

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      instance_warmup        = var.asg_health_check_grace_period
      min_healthy_percentage = 50
    }
  }

  dynamic "tag" {
    for_each = merge(var.tags, {
      Name = "${var.resource_prefix}-app"
    })

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  depends_on = [
    aws_rds_cluster_instance.reader,
    aws_rds_cluster_instance.reader_2,
    aws_lb_listener.http
  ]
}

resource "aws_autoscaling_policy" "app_cpu_target" {
  name                   = "${var.resource_prefix}-cpu-target"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = var.asg_cpu_target_value
  }
}
