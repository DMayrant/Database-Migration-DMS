resource "aws_cloudwatch_log_group" "mysql" {
  for_each = toset([
    "error",
    "general",
    "slowquery"
  ])

  name = "/aws/rds/instance/source-mysql-db/${each.key}"

  retention_in_days = 30
  kms_key_id        = aws_kms_key.cloudwatch.arn

  tags = {
    Name    = "mysql-${each.key}-logs"
    Project = "DMS-Cloud-Migration"
  }
}