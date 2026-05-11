output "asg_name" {
  value = aws_autoscaling_group.app.name
}

output "alb_dns_name" {
  value = aws_lb.app.dns_name
}

output "alb_zone_id" {
  value = aws_lb.app.zone_id
}

output "alarm_topic_arn" {
  value = aws_sns_topic.alarms.arn
}

output "rds_cluster_arn" {
  value = aws_rds_cluster.mysql.arn
}

output "rds_cluster_identifier" {
  value = aws_rds_cluster.mysql.cluster_identifier
}

output "rds_endpoint" {
  value = aws_rds_cluster.mysql.endpoint
}

output "rds_reader_endpoint" {
  value = aws_rds_cluster.mysql.reader_endpoint
}

output "rds_port" {
  value = aws_rds_cluster.mysql.port
}

output "rds_database_name" {
  value = aws_rds_cluster.mysql.database_name
}

output "rds_master_username" {
  value = aws_rds_cluster.mysql.master_username
}

output "rds_reader_instance_id" {
  value = aws_rds_cluster_instance.reader.id
}

output "rds_writer_instance_id" {
  value = var.is_primary_db_region ? aws_rds_cluster_instance.writer[0].id : null
}

output "dashboard_name" {
  value = aws_cloudwatch_dashboard.main.dashboard_name
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "vpc_cidr" {
  value = var.vpc_cidr
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "private_route_table_ids" {
  value = module.vpc.private_route_table_ids
}

output "transit_gateway_id" {
  value = try(aws_ec2_transit_gateway.this[0].id, null)
}

output "transit_gateway_route_table_id" {
  value = try(aws_ec2_transit_gateway.this[0].association_default_route_table_id, null)
}

output "transit_gateway_vpc_attachment_id" {
  value = try(aws_ec2_transit_gateway_vpc_attachment.this[0].id, null)
}
