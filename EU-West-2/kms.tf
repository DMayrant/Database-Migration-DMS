data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

resource "aws_kms_key" "cloudwatch" {
  description             = "KMS encryption for migration logs"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "EnableAccountIAMPermissions"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }

        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogsEncryption"
        Effect = "Allow"

        Principal = {
          Service = "logs.${data.aws_region.current.region}.amazonaws.com"
        }

        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
          "kms:GenerateDataKey",
          "kms:GenerateDataKeyWithoutPlaintext"
        ]

        Resource = "*"

        Condition = {
          ArnEquals = {
            "kms:EncryptionContext:aws:logs:arn" = [
              "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/vpc/flow-logs/eu-west-2",
              "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/rds/instance/target-postgresql-db/postgresql",
              "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/rds/instance/target-postgresql-db/upgrade",
              "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:dms-serverless-replication-${var.dms_replication_config_id}",
              "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/ssm/dms-diagnostic"
            ]
          }
        }
      },
      {
        Sid    = "AllowCloudWatchDescribeKey"
        Effect = "Allow"

        Principal = {
          Service = "logs.${data.aws_region.current.region}.amazonaws.com"
        }

        Action   = "kms:DescribeKey"
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = "migration-cloudwatch-kms"
  }
}

resource "aws_kms_alias" "cloudwatch" {
  name          = "alias/migration-cloudwatch"
  target_key_id = aws_kms_key.cloudwatch.key_id
}