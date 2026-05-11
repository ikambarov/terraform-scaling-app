resource "aws_ec2_transit_gateway_peering_attachment" "primary_secondary" {
  count = var.enable_transit_gateway ? 1 : 0

  provider = aws.primary

  transit_gateway_id      = module.primary.transit_gateway_id
  peer_transit_gateway_id = module.secondary.transit_gateway_id
  peer_region             = var.secondary_region

  tags = merge(local.global_tags, {
    Name = "${local.global_resource_prefix}-primary-secondary-tgw-peering"
  })
}

resource "aws_ec2_transit_gateway_peering_attachment_accepter" "secondary" {
  count = var.enable_transit_gateway ? 1 : 0

  provider = aws.secondary

  transit_gateway_attachment_id = aws_ec2_transit_gateway_peering_attachment.primary_secondary[0].id

  tags = merge(local.secondary_tags, {
    Name = "${local.secondary_resource_prefix}-tgw-peering-accepter"
  })
}

resource "aws_ec2_transit_gateway_route" "primary_to_secondary" {
  count = var.enable_transit_gateway ? 1 : 0

  provider = aws.primary

  destination_cidr_block         = var.secondary_vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_peering_attachment.primary_secondary[0].id
  transit_gateway_route_table_id = module.primary.transit_gateway_route_table_id

  depends_on = [
    aws_ec2_transit_gateway_peering_attachment_accepter.secondary
  ]
}

resource "aws_ec2_transit_gateway_route" "secondary_to_primary" {
  count = var.enable_transit_gateway ? 1 : 0

  provider = aws.secondary

  destination_cidr_block         = var.primary_vpc_cidr
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_peering_attachment_accepter.secondary[0].id
  transit_gateway_route_table_id = module.secondary.transit_gateway_route_table_id

  depends_on = [
    aws_ec2_transit_gateway_peering_attachment_accepter.secondary
  ]
}
