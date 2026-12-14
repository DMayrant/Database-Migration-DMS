data "aws_caller_identity" "current" {}

resource "aws_iam_role" "vpc_flow_logs" {
  name = "dms-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "vpc-flow-logs.amazonaws.com"
      }

      Action = "sts:AssumeRole"

      Condition = {
        StringEquals = {
          "aws:SourceAccount" = data.aws_caller_identity.current.account_id
        }

        ArnLike = {
          "aws:SourceArn" = [
            "arn:aws:ec2:us-east-1:${data.aws_caller_identity.current.account_id}:vpc-flow-log/*",
            "arn:aws:ec2:eu-west-2:${data.aws_caller_identity.current.account_id}:vpc-flow-log/*"
          ]
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "dms-vpc-flow-logs-policy"
  role = aws_iam_role.vpc_flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowSpecificLogStreams"
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = [
          "arn:aws:logs:us-east-1:${data.aws_caller_identity.current.account_id}:log-group:/aws/vpc/flow-logs/us-east-1:log-stream:*",
          "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/vpc/flow-logs/eu-west-2:log-stream:*"
        ]
      },
      {
        Sid    = "AllowSpecificLogGroupDiscovery"
        Effect = "Allow"

        Action = [
          "logs:DescribeLogStreams"
        ]

        Resource = [
          "arn:aws:logs:us-east-1:${data.aws_caller_identity.current.account_id}:log-group:/aws/vpc/flow-logs/us-east-1",
          "arn:aws:logs:eu-west-2:${data.aws_caller_identity.current.account_id}:log-group:/aws/vpc/flow-logs/eu-west-2"
        ]
      },
      {
        Sid      = "AllowRegionalLogGroupDiscovery"
        Effect   = "Allow"
        Action   = "logs:DescribeLogGroups"
        Resource = "*"

        Condition = {
          StringEquals = {
            "aws:RequestedRegion" = [
              "us-east-1",
              "eu-west-2"
            ]
          }
        }
      }
    ]
  })
}

resource "aws_iam_role" "rds_monitoring" {
  name = "dms-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "monitoring.rds.amazonaws.com"
      }

      Action = "sts:AssumeRole"

      Condition = {
        StringEquals = {
          "aws:SourceAccount" = data.aws_caller_identity.current.account_id
        }

        ArnLike = {
          "aws:SourceArn" = [
            "arn:aws:rds:us-east-1:${data.aws_caller_identity.current.account_id}:db:source-mysql-db",
            "arn:aws:rds:eu-west-2:${data.aws_caller_identity.current.account_id}:db:target-postgresql-db"
          ]
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

##################################
# SSM For Diagnostic EC2 Instance
##################################
resource "aws_iam_role" "diagnostic_ssm" {
  name = "dms-diagnostic-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "ec2.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "diagnostic_ssm" {
  role = aws_iam_role.diagnostic_ssm.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "diagnostic" {
  name = "dms-diagnostic-instance-profile"
  role = aws_iam_role.diagnostic_ssm.name
}

#####################################
# DMS VPC Management Role
#####################################

resource "aws_iam_role" "dms_vpc" {
  name = "dms-vpc-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "dms.amazonaws.com"
      }
      Action = "sts:AssumeRole"
      Condition = {
        StringEquals = {
          "aws:SourceAccount" = "739786453678"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "dms_vpc" {
  role       = aws_iam_role.dms_vpc.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonDMSVPCManagementRole"
}

#####################################
# DMS CloudWatch Logs Role
#####################################

resource "aws_iam_role" "dms_cloudwatch" {
  name = "dms-cloudwatch-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "dms.amazonaws.com"
      }
      Action = "sts:AssumeRole"
      Condition = {
        StringEquals = {
          "aws:SourceAccount" = "739786453678"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "dms_cloudwatch" {
  role       = aws_iam_role.dms_cloudwatch.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonDMSCloudWatchLogsRole"
}

#####################################
# DMS Secrets Manager Role
#####################################

resource "aws_iam_role" "dms_secrets" {
  name = "dms-secrets-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "dms.eu-west-2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

#####################################
# DMS Secrets Manager Permissions
#####################################

resource "aws_iam_role_policy" "dms_secrets" {
  name = "dms-secrets-manager-policy"
  role = aws_iam_role.dms_secrets.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "AllowMigrationSecretsAccess"
      Effect = "Allow"

      Action = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ]

      Resource = [
        "arn:aws:secretsmanager:eu-west-2:739786453678:secret:dms-source-mysql-??????",
        "arn:aws:secretsmanager:eu-west-2:739786453678:secret:dms-target-postgresql-??????"
      ]
    }]
  })
}

###########
# DMS SCT
###########
resource "aws_iam_role" "dms_sct_s3" {
  name = "dms-sct-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "dms.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "dms_sct_s3" {
  name = "dms-sct-s3-access"
  role = aws_iam_role.dms_sct_s3.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:GetBucketVersioning"
        ]
        Resource = "arn:aws:s3:::${var.dms_sct_bucket_name}"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::${var.dms_sct_bucket_name}/*"
        Condition = {
          StringEquals = {
            "aws:ResourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}
