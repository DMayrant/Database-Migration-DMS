resource "aws_vpc" "destination" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "dms-destination-vpc"
  }
}

resource "aws_subnet" "destination_private" {
  count = length(var.private_subnets)

  vpc_id                  = aws_vpc.destination.id
  cidr_block              = var.private_subnets[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "destination-private-${count.index + 1}"
  }
}

resource "aws_route_table" "destination_private" {
  vpc_id = aws_vpc.destination.id

  tags = {
    Name = "destination-private-rt"
  }
}

resource "aws_route_table_association" "destination_private" {
  count = length(var.private_subnets)

  subnet_id      = aws_subnet.destination_private[count.index].id
  route_table_id = aws_route_table.destination_private.id
}

#####################################
# Internet Gateway
#####################################

resource "aws_internet_gateway" "destination" {
  vpc_id = aws_vpc.destination.id

  tags = {
    Name = "london-igw"
  }
}

#####################################
# Public Subnet
#####################################

resource "aws_subnet" "destination_public" {
  vpc_id            = aws_vpc.destination.id
  cidr_block        = "10.115.3.0/24"
  availability_zone = "eu-west-2a"

  map_public_ip_on_launch = false

  tags = {
    Name = "london-public-subnet"
  }
}

#####################################
# Elastic IP
#####################################

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "london-nat-eip"
  }
}

#####################################
# NAT Gateway
#####################################

resource "aws_nat_gateway" "destination" {
  allocation_id     = aws_eip.nat.id
  subnet_id         = aws_subnet.destination_public.id
  connectivity_type = "public"

  depends_on = [
    aws_internet_gateway.destination
  ]

  tags = {
    Name = "london-nat-gateway"
  }
}

#####################################
# Public Route Table
#####################################

resource "aws_route_table" "destination_public" {
  vpc_id = aws_vpc.destination.id

  tags = {
    Name = "london-public-rt"
  }
}

#####################################
# Public Internet Route
#####################################

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.destination_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.destination.id
}

#####################################
# Public Route Table Association
#####################################

resource "aws_route_table_association" "destination_public" {
  subnet_id      = aws_subnet.destination_public.id
  route_table_id = aws_route_table.destination_public.id
}

#####################################
# Private NAT Route
#####################################

resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.destination_private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.destination.id
}