resource "aws_ec2_transit_gateway" "this" {
  count = var.enable_transit_gateway ? 1 : 0

  description                     = "${var.resource_prefix} transit gateway"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-tgw"
  })
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  count = var.enable_transit_gateway ? 1 : 0

  subnet_ids         = module.vpc.private_subnets
  transit_gateway_id = aws_ec2_transit_gateway.this[0].id
  vpc_id             = module.vpc.vpc_id
  dns_support        = "enable"

  tags = merge(var.tags, {
    Name = "${var.resource_prefix}-tgw-vpc"
  })
}

resource "aws_route" "transit_gateway_private" {
  count = var.enable_transit_gateway ? local.az_count * length(var.transit_gateway_route_cidr_blocks) : 0

  route_table_id         = module.vpc.private_route_table_ids[count.index % local.az_count]
  destination_cidr_block = var.transit_gateway_route_cidr_blocks[floor(count.index / local.az_count)]
  transit_gateway_id     = aws_ec2_transit_gateway.this[0].id

  depends_on = [
    aws_ec2_transit_gateway_vpc_attachment.this
  ]
}
