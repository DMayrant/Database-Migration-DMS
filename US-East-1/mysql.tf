#########################
# MySQL DB Subnet Group
#########################

resource "aws_db_subnet_group" "mysql" {
  name       = "source-mysql-subnet-group"
  subnet_ids = aws_subnet.source_private[*].id

  tags = {
    Name = "source-mysql-subnet-group"
  }
}

#########################
# MySQL Parameter Group
#########################

resource "aws_db_parameter_group" "mysql" {
  name        = "source-mysql-parameter-group"
  family      = "mysql8.0"
  description = "MySQL parameters for DMS CDC replication"

  parameter {
    name         = "binlog_format"
    value        = "ROW"
    apply_method = "pending-reboot"
  }

  parameter {
    name         = "binlog_row_image"
    value        = "FULL"
    apply_method = "immediate"
  }

  parameter {
    name         = "general_log"
    value        = "1"
    apply_method = "immediate"
  }

  parameter {
    name         = "slow_query_log"
    value        = "1"
    apply_method = "immediate"
  }

  parameter {
    name         = "log_output"
    value        = "FILE"
    apply_method = "immediate"
  }

  parameter {
    name         = "long_query_time"
    value        = "2"
    apply_method = "immediate"
  }

  tags = {
    Name = "source-mysql-parameter-group"
  }
}

#########################
# MySQL RDS Instance
##########################

resource "aws_db_instance" "mysql" {
  identifier     = "source-mysql-db"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.medium"

  db_name  = "sourcedb"
  username = "dbadmin"
  port     = 3306

  manage_master_user_password = true

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.mysql.name
  parameter_group_name   = aws_db_parameter_group.mysql.name
  vpc_security_group_ids = [aws_security_group.mysql.id]

  publicly_accessible = false
  multi_az            = true

  backup_retention_period = 7
  backup_window           = "03:00-04:00"
  maintenance_window      = "sun:04:00-sun:05:00"

  enabled_cloudwatch_logs_exports = [
    "error",
    "general",
    "slowquery"
  ]

  monitoring_interval        = 60
  monitoring_role_arn        = var.rds_monitoring_role_arn
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  deletion_protection = false
  skip_final_snapshot = true

  depends_on = [
    aws_cloudwatch_log_group.mysql
  ]

  #####################################
  # Database Performance Monitoring
  #####################################

  performance_insights_enabled          = true
  performance_insights_retention_period = 465
  database_insights_mode                = "advanced"

  tags = {
    Name          = "source-mysql-db"
    MigrationRole = "Source"
    Engine        = "MySQL"
  }
}