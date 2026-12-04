#####################################
# DMS Replication Subnet Group
#####################################

resource "aws_dms_replication_subnet_group" "migration" {
  replication_subnet_group_id          = "dms-private-subnet-group"
  replication_subnet_group_description = "Private subnets for DMS Serverless"

  subnet_ids = aws_subnet.destination_private[*].id

  tags = {
    Name = "dms-private-subnet-group"
  }
}

#####################################
# DMS Serverless Replication
#####################################

resource "aws_dms_replication_config" "migration" {
  replication_config_identifier = var.dms_replication_config_id

  replication_type = "full-load-and-cdc"

  source_endpoint_arn = aws_dms_endpoint.source_mysql.endpoint_arn
  target_endpoint_arn = aws_dms_endpoint.target_postgresql.endpoint_arn

  start_replication = false

  ###################################
  # Serverless Compute Configuration
  ###################################

  compute_config {
    min_capacity_units = 1
    max_capacity_units = 4

    multi_az = true

    replication_subnet_group_id = aws_dms_replication_subnet_group.migration.id

    vpc_security_group_ids = [
      aws_security_group.dms.id
    ]
  }

  ###################################
  # Table Mapping
  ###################################

  table_mappings = jsonencode({
    rules = [
      {
        "rule-type" = "selection"
        "rule-id"   = "1"
        "rule-name" = "include-source-tables"

        "object-locator" = {
          "schema-name" = "sourcedb"
          "table-name"  = "%"
        }

        "rule-action" = "include"
      }
    ]
  })

  ###################################
  # Replication Settings
  ###################################

  replication_settings = jsonencode({

    TargetMetadata = {
      SupportLobs        = true
      FullLobMode        = false
      LimitedSizeLobMode = true
      LobMaxSize         = 32
      BatchApplyEnabled  = false
    }

    FullLoadSettings = {
      TargetTablePrepMode           = "DO_NOTHING"
      MaxFullLoadSubTasks           = 8
      TransactionConsistencyTimeout = 600
      CommitRate                    = 10000
    }

    Logging = {
      EnableLogging = true
    }

    ValidationSettings = {
      EnableValidation = true
    }

    ControlTablesSettings = {
      ControlSchema               = "dms_control"
      HistoryTableEnabled         = true
      StatusTableEnabled          = true
      SuspendedTablesTableEnabled = true
    }

    ErrorBehavior = {
      DataErrorPolicy           = "LOG_ERROR"
      DataTruncationErrorPolicy = "STOP_TASK"
      TableErrorPolicy          = "SUSPEND_TABLE"
      ApplyErrorInsertPolicy    = "LOG_ERROR"
      ApplyErrorUpdatePolicy    = "LOG_ERROR"
      ApplyErrorDeletePolicy    = "LOG_ERROR"
    }
  })

  tags = {
    Name          = "mysql-to-postgresql-serverless"
    MigrationType = "Heterogeneous"
  }

  depends_on = [
    aws_vpc_endpoint.secretsmanager
  ]
}