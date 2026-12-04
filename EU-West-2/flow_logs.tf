resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/flow-logs/eu-west-2"
  retention_in_days = 30
  kms_key_id        = aws_kms_key.cloudwatch.arn

  tags = {
    Name = "destination-vpc-flow-logs"
  }
}

resource "aws_flow_log" "destination" {
  vpc_id                   = aws_vpc.destination.id
  traffic_type             = "ALL"
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn             = var.flow_logs_role_arn
  max_aggregation_interval = 60

  tags = {
    Name = "destination-vpc-flow-logs"
  }
}