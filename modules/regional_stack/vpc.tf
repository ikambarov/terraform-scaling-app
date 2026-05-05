module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.6.1"

  name = var.resource_prefix
  cidr = var.vpc_cidr

  azs             = slice(data.aws_availability_zones.this.names, 0, local.az_count)
  public_subnets  = slice(var.public_subnet_cidrs, 0, local.az_count)
  private_subnets = slice(var.private_subnet_cidrs, 0, local.az_count)

  enable_dns_hostnames = true
  enable_dns_support   = true

  create_igw              = true
  enable_nat_gateway      = true
  one_nat_gateway_per_az  = true
  map_public_ip_on_launch = true

  tags = var.tags
}
