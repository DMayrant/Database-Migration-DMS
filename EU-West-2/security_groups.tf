############################################
# DMS Schema Conversion and DMS Serverless
############################################

data "aws_prefix_list" "s3" {
  name = "com.amazonaws.eu-west-2.s3"
}

resource "aws_security_group" "dms" {
  name        = "dms-migration-sg"
  description = "Security group for DMS migration"
  vpc_id      = aws_vpc.destination.id

  egress {
    description = "Source MySQL in Virginia"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.110.0.0/16"] # The CIDR block of the source VPC or On-Premise
  }

  egress {
    description = "Target PostgreSQL in London"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "HTTPS to AWS interface endpoints"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description     = "HTTPS to regional S3 gateway endpoint"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    prefix_list_ids = [data.aws_prefix_list.s3.id]
  }

  tags = {
    Name = "dms-migration-sg"
  }
}

##########################
# Diagnostic EC2 Instance
##########################

resource "aws_security_group" "diagnostic" {
  name        = "diagnostic-ec2-sg"
  description = "Private EC2 for connectivity testing"
  vpc_id      = aws_vpc.destination.id

  egress {
    description = "Test source MySQL connectivity"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.110.0.0/16"] # The CIDR block of the source VPC or On-Premise
  }

  # Outbound Rule to the Internet via NAT Gateway for downloads and updates 
  egress {
    description = "HTTPS outbound via NAT Gateway"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Test target PostgreSQL connectivity"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "Systems Manager HTTPS connectivity"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = {
    Name = "diagnostic-ec2-sg"
  }
}

# ######################
# Target PostgreSQL RDS
# #####################

resource "aws_security_group" "postgresql" {
  name        = "target-postgresql-sg"
  description = "Allow PostgreSQL migration traffic"
  vpc_id      = aws_vpc.destination.id

  ingress {
    description = "PostgreSQL from DMS"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"

    security_groups = [
      aws_security_group.dms.id
    ]
  }

  ingress {
    description = "PostgreSQL from diagnostic EC2"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"

    security_groups = [
      aws_security_group.diagnostic.id
    ]
  }

  tags = {
    Name = "target-postgresql-sg"
  }
}

######################################
# Systems Manager Interface Endpoints
######################################

resource "aws_security_group" "ssm" {
  name        = "ssm-endpoints-sg"
  description = "Allow private Systems Manager access"
  vpc_id      = aws_vpc.destination.id

  ingress {
    description = "HTTPS from diagnostic EC2"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"

    security_groups = [
      aws_security_group.diagnostic.id
    ]
  }

  tags = {
    Name = "ssm-endpoints-sg"
  }
}

##############################################
# Secrets Manager and AWS Interface Endpoints
##############################################

resource "aws_security_group" "endpoints" {
  name        = "interface-endpoints-sg"
  description = "Private AWS service connectivity"
  vpc_id      = aws_vpc.destination.id

  ingress {
    description = "HTTPS from DMS and diagnostic EC2"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"

    security_groups = [
      aws_security_group.dms.id,
      aws_security_group.diagnostic.id
    ]
  }

  tags = {
    Name = "interface-endpoints-sg"
  }
}