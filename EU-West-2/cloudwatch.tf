##################################
# PostgreSQL RDS CloudWatch Logs
##################################

resource "aws_cloudwatch_log_group" "postgresql" {
  for_each = toset([
    "postgresql",
    "upgrade"
  ])

  name              = "/aws/rds/instance/target-postgresql-db/${each.key}"
  retention_in_days = 30
  kms_key_id        = aws_kms_key.cloudwatch.arn

  tags = {
    Name    = "postgresql-${each.key}-logs"
    Service = "RDS"
  }
}

#####################################
# DMS Serverless CloudWatch Logs
#####################################

resource "aws_cloudwatch_log_group" "dms_serverless" {
  name              = "dms-serverless-replication-${var.dms_replication_config_id}"
  retention_in_days = 30
  kms_key_id        = aws_kms_key.cloudwatch.arn

  tags = {
    Name    = "dms-serverless-logs"
    Service = "DMS"
  }
}

################################
# Systems Manager Session Logs
################################

resource "aws_cloudwatch_log_group" "ssm" {
  name              = "/aws/ssm/dms-diagnostic"
  retention_in_days = 30
  kms_key_id        = aws_kms_key.cloudwatch.arn

  tags = {
    Name    = "diagnostic-ssm-session-logs"
    Service = "SSM"
  }
}

################################
# PostgreSQL CPU Utilization Alarm
################################

resource "aws_cloudwatch_metric_alarm" "postgresql_cpu" {
  alarm_name          = "postgresql-high-cpu"
  alarm_description   = "PostgreSQL CPU utilization exceeds 80 percent"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  threshold           = 80

  namespace   = "AWS/RDS"
  metric_name = "CPUUtilization"
  period      = 60
  statistic   = "Average"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.postgresql.identifier
  }

  treat_missing_data = "missing"

  tags = {
    Name = "postgresql-cpu-alarm"
  }
}

#####################################
# PostgreSQL Free Storage Alarm
#####################################

resource "aws_cloudwatch_metric_alarm" "postgresql_storage" {
  alarm_name          = "postgresql-low-storage"
  alarm_description   = "PostgreSQL free storage below 5 GiB"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  threshold           = 5368709120

  namespace   = "AWS/RDS"
  metric_name = "FreeStorageSpace"
  period      = 60
  statistic   = "Average"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.postgresql.identifier
  }

  treat_missing_data = "missing"

  tags = {
    Name = "postgresql-storage-alarm"
  }
}

#####################################
# Diagnostic EC2 Status Check Alarm
#####################################

resource "aws_cloudwatch_metric_alarm" "diagnostic_status" {
  alarm_name          = "diagnostic-ec2-status-failure"
  alarm_description   = "Diagnostic EC2 status check failed"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  threshold           = 0

  namespace   = "AWS/EC2"
  metric_name = "StatusCheckFailed"
  period      = 60
  statistic   = "Maximum"

  dimensions = {
    InstanceId = aws_instance.diagnostic.id
  }

  treat_missing_data = "missing"

  tags = {
    Name = "diagnostic-ec2-status-alarm"
  }
}

#####################################
# PostgreSQL Freeable Memory Alarm
#####################################

resource "aws_cloudwatch_metric_alarm" "postgresql_memory" {
  alarm_name          = "postgresql-low-memory"
  alarm_description   = "PostgreSQL freeable memory below 256 MiB"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  threshold           = 268435456

  namespace   = "AWS/RDS"
  metric_name = "FreeableMemory"
  period      = 60
  statistic   = "Average"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.postgresql.identifier
  }

  treat_missing_data = "missing"

  tags = {
    Name = "postgresql-memory-alarm"
  }
}