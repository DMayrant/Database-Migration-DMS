#####################################
# VPC Flow Logs IAM Role
#####################################

output "flow_logs_role_arn" {
  description = "IAM role ARN for VPC Flow Logs"
  value       = aws_iam_role.vpc_flow_logs.arn
}

#####################################
# RDS Enhanced Monitoring IAM Role
#####################################

output "rds_monitoring_role_arn" {
  description = "IAM role ARN for RDS Enhanced Monitoring"
  value       = aws_iam_role.rds_monitoring.arn
}

#####################################
# Diagnostic EC2 SSM IAM Role
#####################################

output "diagnostic_ssm_role_arn" {
  description = "IAM role ARN for diagnostic EC2 Systems Manager access"
  value       = aws_iam_role.diagnostic_ssm.arn
}

#####################################
# Diagnostic EC2 Instance Profile
#####################################

output "ssm_instance_profile_name" {
  description = "IAM instance profile name for diagnostic EC2"
  value       = aws_iam_instance_profile.diagnostic.name
}

output "ssm_instance_profile_arn" {
  description = "IAM instance profile ARN for diagnostic EC2"
  value       = aws_iam_instance_profile.diagnostic.arn
}