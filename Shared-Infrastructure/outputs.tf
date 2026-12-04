#####################################
# VPC Peering Connection
#####################################

output "vpc_peering_connection_id" {
  description = "Cross-region VPC peering connection ID"
  value       = aws_vpc_peering_connection.migration.id
}

output "vpc_peering_status" {
  description = "VPC peering connection acceptance status"
  value       = aws_vpc_peering_connection_accepter.migration.accept_status
}

#####################################
# Virginia to London Route
#####################################

output "virginia_to_london_route_id" {
  description = "Route ID from Virginia to London"
  value       = aws_route.virginia_to_london.id
}

#####################################
# London to Virginia Route
#####################################

output "london_to_virginia_route_id" {
  description = "Route ID from London to Virginia"
  value       = aws_route.london_to_virginia.id
}