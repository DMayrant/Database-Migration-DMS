variable "vpc_cidr" {
  description = "CIDR block for the source VPC"
  type        = string
  default     = "10.110.0.0/16"
}

variable "private_subnets" {
  description = "Source private subnet CIDR blocks"
  type        = list(string)

  default = [
    "10.110.10.0/24",
    "10.110.15.0/24"
  ]
}

variable "availability_zones" {
  description = "Source Availability Zones"
  type        = list(string)

  default = [
    "us-east-1a",
    "us-east-1b"
  ]
}

#################################
# MYSQL Cloudwatch Monitoring Role
#################################

variable "rds_monitoring_role_arn" {
  description = "IAM role ARN for RDS Enhanced Monitoring"
  type        = string
}

################
# VPC Flow Logs
################

variable "flow_logs_role_arn" {
  description = "IAM role ARN for VPC Flow Logs"
  type        = string
}