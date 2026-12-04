###################################
# Cross-Region VPC Peering Request
###################################

resource "aws_vpc_peering_connection" "migration" {
  provider = aws

  vpc_id      = data.terraform_remote_state.virginia.outputs.vpc_id
  peer_vpc_id = data.terraform_remote_state.london.outputs.vpc_id
  peer_region = "eu-west-2"

  auto_accept = false

  tags = {
    Name = "virginia-to-london-peering"
    Side = "Requester"
  }
}

###################################
# Accept VPC Peering in London
###################################

resource "aws_vpc_peering_connection_accepter" "migration" {
  provider = aws.london

  vpc_peering_connection_id = aws_vpc_peering_connection.migration.id
  auto_accept               = true

  tags = {
    Name = "london-to-virginia-peering"
    Side = "Accepter"
  }
}

###########################
# Virginia DNS Resolution
###########################

resource "aws_vpc_peering_connection_options" "virginia" {
  provider = aws

  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.migration.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

#########################
# London DNS Resolution
########################

resource "aws_vpc_peering_connection_options" "london" {
  provider = aws.london

  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.migration.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

#####################################
# Virginia to London Route
#####################################

resource "aws_route" "virginia_to_london" {
  provider = aws

  route_table_id            = data.terraform_remote_state.virginia.outputs.private_route_table_id
  destination_cidr_block    = data.terraform_remote_state.london.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.migration.id
}

#####################################
# London to Virginia Route
#####################################

resource "aws_route" "london_to_virginia" {
  provider = aws.london

  route_table_id            = data.terraform_remote_state.london.outputs.private_route_table_id
  destination_cidr_block    = data.terraform_remote_state.virginia.outputs.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.migration.id
}