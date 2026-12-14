########################################
# Source MySQL Database in Virginia
########################################

data "aws_db_instance" "source_mysql" {
  region                 = "us-east-1"
  db_instance_identifier = "source-mysql-db"
}

########################################
# DMS Schema Conversion Instance Profile
########################################

resource "aws_dms_instance_profile" "sct" {
  name                    = "dms-schema-conversion-profile"
  description             = "Private cross-region schema conversion"
  publicly_accessible     = false
  network_type            = "IPV4"
  subnet_group_identifier = aws_dms_replication_subnet_group.migration.id

  vpc_security_group_ids = [
    aws_security_group.dms.id
  ]

  tags = {
    Name = "dms-schema-conversion-profile"
  }
}

########################################
# Source MySQL Data Provider
########################################

resource "aws_dms_data_provider" "mysql" {
  name        = "source-mysql-virginia"
  description = "Source MySQL database in us-east-1"
  engine      = "mysql"

  settings {
    mysql_settings {
      server_name = data.aws_db_instance.source_mysql.address
      port        = 3306
      ssl_mode    = "require"
    }
  }

  tags = {
    Name = "source-mysql-virginia"
  }
}

########################################
# Target PostgreSQL Data Provider
########################################

resource "aws_dms_data_provider" "postgresql" {
  name        = "target-postgresql-london"
  description = "Target PostgreSQL database in eu-west-2"
  engine      = "postgres"

  settings {
    postgresql_settings {
      server_name   = aws_db_instance.postgresql.address
      port          = 5432
      database_name = aws_db_instance.postgresql.db_name
      ssl_mode      = "require"
    }
  }

  tags = {
    Name = "target-postgresql-london"
  }
}

########################################
# DMS Schema Conversion Migration Project
########################################

resource "aws_dms_migration_project" "sct" {
  name                 = "mysql-to-postgresql-sct"
  description          = "Heterogeneous MySQL to PostgreSQL conversion"
  instance_profile_arn = aws_dms_instance_profile.sct.arn

  source_data_provider_descriptor {
    data_provider_arn               = aws_dms_data_provider.mysql.arn
    secrets_manager_secret_id       = aws_secretsmanager_secret.mysql.arn
    secrets_manager_access_role_arn = var.dms_secrets_role_arn
  }

  target_data_provider_descriptor {
    data_provider_arn               = aws_dms_data_provider.postgresql.arn
    secrets_manager_secret_id       = aws_secretsmanager_secret.postgresql.arn
    secrets_manager_access_role_arn = var.dms_secrets_role_arn 
  }

  schema_conversion_application_attributes {
    s3_bucket_path     = "s3://${aws_s3_bucket.sct.bucket}"
    s3_bucket_role_arn = var.dms_sct_s3_role_arn
  }

  depends_on = [
    aws_s3_bucket_versioning.sct,
    aws_s3_bucket_public_access_block.sct,
    aws_s3_bucket_server_side_encryption_configuration.sct
  ]

  tags = {
    Name = "mysql-to-postgresql-sct"
  }
}