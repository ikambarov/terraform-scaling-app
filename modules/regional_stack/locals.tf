locals {
  az_count = min(3, length(data.aws_availability_zones.this.names))

  alb_security_group_description = var.region_role == "primary" ? "Client Tracker ALB traffic" : "Client Tracker secondary ALB traffic"
  app_security_group_description = var.region_role == "primary" ? "Client Tracker EC2 traffic from the ALB" : "Client Tracker secondary EC2 traffic from the ALB"
  rds_security_group_description = var.region_role == "primary" ? "MySQL access from the app security group" : "Aurora MySQL access from the secondary app security group"
  rds_ingress_description        = var.region_role == "primary" ? "MySQL from app" : "MySQL from secondary app"

  rds_instance_ids = merge(
    {
      reader = aws_rds_cluster_instance.reader.id
    },
    var.is_primary_db_region ? tomap({
      writer = aws_rds_cluster_instance.writer[0].id
      }) : tomap({
      reader_2 = aws_rds_cluster_instance.reader_2[0].id
    })
  )

  rds_cpu_connection_metrics = concat(
    [
      ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_rds_cluster_instance.reader.id, { label = "Reader CPU" }],
      [".", "DatabaseConnections", ".", aws_rds_cluster_instance.reader.id, { label = "Reader connections" }]
    ],
    var.is_primary_db_region ? [
      ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_rds_cluster_instance.writer[0].id, { label = "Writer CPU" }],
      [".", "DatabaseConnections", ".", aws_rds_cluster_instance.writer[0].id, { label = "Writer connections" }]
      ] : [
      ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_rds_cluster_instance.reader_2[0].id, { label = "Reader 2 CPU" }],
      [".", "DatabaseConnections", ".", aws_rds_cluster_instance.reader_2[0].id, { label = "Reader 2 connections" }]
    ]
  )

  rds_storage_latency_metrics = concat(
    [
      ["AWS/RDS", "VolumeBytesUsed", "DBClusterIdentifier", aws_rds_cluster.mysql.cluster_identifier],
      ["AWS/RDS", "ReadLatency", "DBInstanceIdentifier", aws_rds_cluster_instance.reader.id, { label = "Reader read latency" }]
    ],
    var.is_primary_db_region ? [
      ["AWS/RDS", "ReadLatency", "DBInstanceIdentifier", aws_rds_cluster_instance.writer[0].id, { label = "Writer read latency" }],
      ["AWS/RDS", "WriteLatency", "DBInstanceIdentifier", aws_rds_cluster_instance.writer[0].id, { label = "Writer write latency" }],
      [".", ".", ".", aws_rds_cluster_instance.reader.id, { label = "Reader write latency" }]
      ] : [
      ["AWS/RDS", "ReadLatency", "DBInstanceIdentifier", aws_rds_cluster_instance.reader_2[0].id, { label = "Reader 2 read latency" }]
    ]
  )
}
