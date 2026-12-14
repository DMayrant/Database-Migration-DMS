#########
# VPC
#########

variable "vpc_cidr" {
  description = "CIDR block for the destination VPC"
  type        = string
  default     = "10.115.0.0/16"
}

variable "private_subnets" {
  description = "Destination private subnet CIDR blocks"
  type        = list(string)

  default = [
    "10.115.10.0/24",
    "10.115.15.0/24"
  ]
}

variable "availability_zones" {
  description = "Destination Availability Zones"
  type        = list(string)

  default = [
    "eu-west-2a",
    "eu-west-2b"
  ]
}

################
# VPC Flow Logs
################

variable "flow_logs_role_arn" {
  description = "IAM role ARN for VPC Flow Logs"
  type        = string
}

#######################
# SSM Instance Profile
#######################
variable "ssm_instance_profile_name" {
  description = "IAM instance profile for SSM-managed EC2"
  type        = string
}

################
# DMS Serverless
################

variable "dms_replication_config_id" {
  description = "DMS Serverless replication configuration identifier"
  type        = string
  default     = "mysql-to-postgresql"
}

################
# DMS Endpoints
################

variable "dms_secrets_role_arn" {
  description = "IAM role ARN for DMS Secrets Manager access"
  type        = string
}

#############
# PostgresSQL 
#############
variable "rds_monitoring_role_arn" {
  description = "IAM role ARN for RDS Enhanced Monitoring"
  type        = string
}

###########
# SCT Tool
###########
variable "dms_sct_s3_role_arn" {
  description = "IAM role for DMS Schema Conversion S3 access"
  type        = string
}
