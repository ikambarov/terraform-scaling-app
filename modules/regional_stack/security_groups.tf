resource "aws_security_group" "alb" {
  name        = "${var.resource_prefix}-alb"
  description = local.alb_security_group_description
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "HTTP from CloudFront"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront_origin_facing.id]
  }

  ingress {
    description     = "HTTP from ${var.region_role} canary"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.canary.id]
  }

  ingress {
    description = "HTTP from ${var.region_role} canary NAT"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [for ip in module.vpc.nat_public_ips : "${ip}/32"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-alb"
  })
}

resource "aws_security_group" "app" {
  name        = "${var.resource_prefix}-app"
  description = local.app_security_group_description
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-app"
  })
}

resource "aws_security_group" "rds" {
  name        = "${var.resource_prefix}-rds"
  description = local.rds_security_group_description
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = local.rds_ingress_description
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-rds"
  })
}

resource "aws_security_group" "canary" {
  name        = "${var.resource_prefix}-canary"
  description = "Client Tracker ${var.region_role} Synthetics canary traffic"
  vpc_id      = module.vpc.vpc_id

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-canary"
  })
}
