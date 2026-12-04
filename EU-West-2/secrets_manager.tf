#####################################
# MySQL Migration Secret
#####################################

resource "aws_secretsmanager_secret" "mysql" {
  name                    = "dms-source-mysql"
  description             = "DMS credentials for Virginia MySQL"
  recovery_window_in_days = 7

  tags = {
    Name          = "dms-source-mysql"
    MigrationRole = "Source"
    Engine        = "MySQL"
  }
}

#####################################
# PostgreSQL Migration Secret
#####################################

resource "aws_secretsmanager_secret" "postgresql" {
  name                    = "dms-target-postgresql"
  description             = "DMS credentials for London PostgreSQL"
  recovery_window_in_days = 7

  tags = {
    Name          = "dms-target-postgresql"
    MigrationRole = "Target"
    Engine        = "PostgreSQL"
  }
}