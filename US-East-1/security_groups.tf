resource "aws_security_group" "mysql" {
  name        = "source-mysql-sg"
  description = "Allow MySQL connectivity from London"
  vpc_id      = aws_vpc.source.id

  ingress {
    description = "MySQL cross-region connectivity"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.115.0.0/16"] # Allow traffic from the destination VPC in London (EU-West-2)
  }

  tags = {
    Name = "source-mysql-sg"
  }
}