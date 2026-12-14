###########################
# VPC Destination EU-West-2
############################

output "vpc_id" {
  description = "Destination VPC ID"
  value       = aws_vpc.destination.id
}

output "vpc_cidr" {
  description = "Destination VPC CIDR block"
  value       = aws_vpc.destination.cidr_block
}

output "private_subnet_ids" {
  description = "Destination private subnet IDs"
  value       = aws_subnet.destination_private[*].id
}

output "private_subnet_cidrs" {
  description = "Destination private subnet CIDR blocks"
  value       = aws_subnet.destination_private[*].cidr_block
}

output "private_route_table_id" {
  description = "Destination private route table ID"
  value       = aws_route_table.destination_private.id
}

##########################
# Diagnostic EC2 Instance
##########################

output "diagnostic_instance_id" {
  description = "Diagnostic EC2 instance ID"
  value       = aws_instance.diagnostic.id
}

output "diagnostic_private_ip" {
  description = "Diagnostic EC2 private IP address"
  value       = aws_instance.diagnostic.private_ip
}

#######################
# DMS endpoint Outputs
########################
output "dms_source_endpoint_arn" {
  value = aws_dms_endpoint.source_mysql.endpoint_arn
}

output "dms_target_endpoint_arn" {
  value = aws_dms_endpoint.target_postgresql.endpoint_arn
}

output "dms_replication_subnet_group_id" {
  value = aws_dms_replication_subnet_group.migration.id
}

#########################
# PostgresSQL RDS Outputs
#########################
output "postgresql_endpoint" {
  description = "PostgreSQL RDS endpoint including port"
  value       = aws_db_instance.postgresql.endpoint
}

output "postgresql_address" {
  description = "PostgreSQL RDS hostname"
  value       = aws_db_instance.postgresql.address
}

output "postgresql_port" {
  value = aws_db_instance.postgresql.port
}

output "postgresql_database_name" {
  value = aws_db_instance.postgresql.db_name
}

output "postgresql_secret_arn" {
  description = "RDS-managed master credentials secret ARN"
  value       = aws_db_instance.postgresql.master_user_secret[0].secret_arn
}

#################
# DMS SCT S3 Role
#################
output "dms_sct_s3_role_arn" {
  value = var.dms_sct_s3_role_arn
}
