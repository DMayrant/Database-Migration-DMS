#####################################
# IAM Roles
#####################################

flow_logs_role_arn      = "arn:aws:iam::739786453678:role/dms-vpc-flow-logs-role"
rds_monitoring_role_arn = "arn:aws:iam::739786453678:role/dms-rds-monitoring-role"

#####################################
# Systems Manager
#####################################

ssm_instance_profile_name = "dms-diagnostic-instance-profile"

dms_secrets_role_arn = "arn:aws:iam::739786453678:role/dms-secrets-manager-role"

#####################################
# DMS Serverless
#####################################

dms_replication_config_id = "mysql-to-postgresql"

##################
# DMS SCT S3 Role
##################

dms_sct_s3_role_arn = "arn:aws:iam::739786453678:role/dms-sct-s3-role"