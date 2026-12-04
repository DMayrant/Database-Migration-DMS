#####################################
# PostgreSQL DB Subnet Group
#####################################

resource "aws_db_subnet_group" "postgresql" {
  name        = "target-postgresql-subnet-group"
  description = "Private subnets for PostgreSQL RDS"

  subnet_ids = aws_subnet.destination_private[*].id

  tags = {
    Name = "target-postgresql-subnet-group"
  }
}

#####################################
# PostgreSQL Parameter Group
#####################################

resource "aws_db_parameter_group" "postgresql" {
  name        = "target-postgresql-parameter-group"
  family      = "postgres16"
  description = "PostgreSQL migration parameters"

  parameter {
    name         = "rds.force_ssl"
    value        = "1"
    apply_method = "pending-reboot"
  }

  parameter {
    name         = "log_connections"
    value        = "1"
    apply_method = "immediate"
  }

  parameter {
    name         = "log_disconnections"
    value        = "1"
    apply_method = "immediate"
  }

  parameter {
    name         = "log_min_duration_statement"
    value        = "2000"
    apply_method = "immediate"
  }

  tags = {
    Name = "target-postgresql-parameter-group"
  }
}

#####################################
# PostgreSQL RDS Instance
#####################################

resource "aws_db_instance" "postgresql" {
  identifier = "target-postgresql-db"

  engine         = "postgres"
  engine_version = "16"
  instance_class = "db.t3.medium"

  db_name  = "targetdb"
  username = "dbadmin"
  port     = 5432

  manage_master_user_password = true

  ###################################
  # Storage Configuration
  ###################################

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  ###################################
  # Network Configuration
  ###################################

  db_subnet_group_name = aws_db_subnet_group.postgresql.name
  parameter_group_name = aws_db_parameter_group.postgresql.name

  vpc_security_group_ids = [
    aws_security_group.postgresql.id
  ]

  publicly_accessible = false
  multi_az            = true

  ###################################
  # Backup and Maintenance
  ###################################

  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  ###################################
  # CloudWatch Logging
  ###################################

  enabled_cloudwatch_logs_exports = [
    "postgresql",
    "upgrade"
  ]

  monitoring_interval = 60
  monitoring_role_arn = var.rds_monitoring_role_arn

  ###################################
  # Lifecycle Configuration
  ###################################

  deletion_protection = false
  skip_final_snapshot = true
  apply_immediately   = false

  depends_on = [
    aws_cloudwatch_log_group.postgresql
  ]

  ##################################### 
  # Database Performance Monitoring
  ####################################

  performance_insights_enabled          = true
  performance_insights_retention_period = 465
  database_insights_mode                = "advanced"
  tags = {
    Name          = "target-postgresql-db"
    MigrationRole = "Destination"
    MigrationType = "Heterogeneous"
    Region        = "eu-west-2"
  }
}