#####################################
# RDS CA Certificate
#####################################

resource "aws_dms_certificate" "mysql" {
  certificate_id  = "rds-mysql-virginia-ca"
  certificate_pem = file("${path.module}/certificates/us-east-1-bundle.pem")
}

#####################################
# MySQL Source Endpoint — Virginia
#####################################

resource "aws_dms_endpoint" "source_mysql" {
  endpoint_id   = "source-mysql-virginia"
  endpoint_type = "source"
  engine_name   = "mysql"

  secrets_manager_arn             = aws_secretsmanager_secret.mysql.arn
  secrets_manager_access_role_arn = var.dms_secrets_role_arn

  ssl_mode        = "verify-ca"
  certificate_arn = aws_dms_certificate.mysql.certificate_arn

  tags = {
    Name   = "source-mysql-endpoint"
    Region = "us-east-1"
  }

  depends_on = [
    aws_vpc_endpoint.secretsmanager
  ]
}

#####################################
# PostgreSQL Target Endpoint — London
#####################################

resource "aws_dms_endpoint" "target_postgresql" {
  endpoint_id   = "target-postgresql-london"
  endpoint_type = "target"
  engine_name   = "postgres"

  database_name = aws_db_instance.postgresql.db_name

  secrets_manager_arn             = aws_secretsmanager_secret.postgresql.arn
  secrets_manager_access_role_arn = var.dms_secrets_role_arn

  ssl_mode = "require"

  tags = {
    Name   = "target-postgresql-endpoint"
    Region = "eu-west-2"
  }

  depends_on = [
    aws_vpc_endpoint.secretsmanager,
    aws_db_instance.postgresql
  ]
}