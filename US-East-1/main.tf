resource "aws_vpc" "source" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "dms-source-vpc"
  }
}

resource "aws_subnet" "source_private" {
  count = length(var.private_subnets)

  vpc_id                  = aws_vpc.source.id
  cidr_block              = var.private_subnets[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "source-private-${count.index + 1}"
  }
}

resource "aws_route_table" "source_private" {
  vpc_id = aws_vpc.source.id

  tags = {
    Name = "source-private-rt"
  }
}

resource "aws_route_table_association" "source_private" {
  count = length(var.private_subnets)

  subnet_id      = aws_subnet.source_private[count.index].id
  route_table_id = aws_route_table.source_private.id
}