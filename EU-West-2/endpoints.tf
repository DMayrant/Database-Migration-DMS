#####################################
# Systems Manager Interface Endpoint
######################################

resource "aws_vpc_endpoint" "ssm" {
  vpc_id            = aws_vpc.destination.id
  service_name      = "com.amazonaws.eu-west-2.ssm"
  vpc_endpoint_type = "Interface"

  subnet_ids = aws_subnet.destination_private[*].id

  security_group_ids = [
    aws_security_group.ssm.id
  ]

  private_dns_enabled = true

  tags = {
    Name = "ssm-interface-endpoint"
  }
}

#################################
# SSM Messages Interface Endpoint
#################################

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id            = aws_vpc.destination.id
  service_name      = "com.amazonaws.eu-west-2.ssmmessages"
  vpc_endpoint_type = "Interface"

  subnet_ids = aws_subnet.destination_private[*].id

  security_group_ids = [
    aws_security_group.ssm.id
  ]

  private_dns_enabled = true

  tags = {
    Name = "ssmmessages-interface-endpoint"
  }
}

######################################
# Secrets Manager Interface Endpoint
######################################

resource "aws_vpc_endpoint" "secretsmanager" {
  vpc_id            = aws_vpc.destination.id
  service_name      = "com.amazonaws.eu-west-2.secretsmanager"
  vpc_endpoint_type = "Interface"

  subnet_ids = aws_subnet.destination_private[*].id

  security_group_ids = [
    aws_security_group.endpoints.id
  ]

  private_dns_enabled = true

  tags = {
    Name = "secretsmanager-interface-endpoint"
  }
}

#######################################
# CloudWatch Logs Interface Endpoint
#########################################

resource "aws_vpc_endpoint" "cloudwatch_logs" {
  vpc_id            = aws_vpc.destination.id
  service_name      = "com.amazonaws.eu-west-2.logs"
  vpc_endpoint_type = "Interface"

  subnet_ids = aws_subnet.destination_private[*].id

  security_group_ids = [
    aws_security_group.endpoints.id
  ]

  private_dns_enabled = true

  tags = {
    Name = "cloudwatch-logs-interface-endpoint"
  }
}

#######################
# S3 Gateway Endpoint
#######################

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.destination.id
  service_name      = "com.amazonaws.eu-west-2.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.destination_private.id
  ]

  tags = {
    Name = "s3-gateway-endpoint"
  }
}