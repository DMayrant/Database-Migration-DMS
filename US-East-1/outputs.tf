######################
# VPC Source US-East-1
######################

output "vpc_id" {
  description = "Source VPC ID"
  value       = aws_vpc.source.id
}

output "vpc_cidr" {
  description = "Source VPC CIDR block"
  value       = aws_vpc.source.cidr_block
}

output "private_subnet_ids" {
  description = "Source private subnet IDs"
  value       = aws_subnet.source_private[*].id
}

output "private_subnet_cidrs" {
  description = "Source private subnet CIDR blocks"
  value       = aws_subnet.source_private[*].cidr_block
}

output "private_route_table_id" {
  description = "Source private route table ID"
  value       = aws_route_table.source_private.id
}

##################
# MYSQL Source DB 
##################

output "mysql_endpoint" {
  description = "Source MySQL connection endpoint"
  value       = aws_db_instance.mysql.endpoint
}

output "mysql_address" {
  description = "Source MySQL hostname"
  value       = aws_db_instance.mysql.address
}

output "mysql_port" {
  description = "Source MySQL database port"
  value       = aws_db_instance.mysql.port
}

output "mysql_database_name" {
  description = "Source database name"
  value       = aws_db_instance.mysql.db_name
}

output "mysql_secret_arn" {
  description = "RDS-managed Secrets Manager secret ARN"
  value       = aws_db_instance.mysql.master_user_secret[0].secret_arn
}