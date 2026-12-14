# AWS Database Migration Service DMS 🏢

AWS DMS is used during cloud migrations to move on-premise databases to AWS, or from one region to another. AWS DMS Schema Conversion and AWS Schema Conversion Tool (AWS SCT) are used to convert a legacy database on-premise to a more modern schema for AWS RDS during a heterogenous migration 

AWS DMS Serverless is a valuable approach for customers because AWS manages the provisioning, scaling, and maintenance of the underlying replication infrastructure, reducing operational overhead.

![image alt](https://github.com/DMayrant/Database-Migration-DMS/blob/main/AWS%20DMS.jpeg?raw=true)

# S3 Backend bucket 🪣
```bash 
aws s3api create-bucket \
  --bucket migration-dms-tfstate-2026 \
  --region us-east-1

  aws s3api head-bucket \
  --bucket migration-dms-tfstate-2026
  ```

# CloudWatch Log Groups ⏱️
```bash
aws logs describe-log-groups \
  --region us-east-1 \
  --query 'logGroups[].logGroupName' \
  --output table
``` 

# Terraform 🏗️
```bash
terraform init 
terraform fmt check -recursive
terraform validate 
terraform plan 
terraform output -json
terraform output -raw <resource_id>
checkov -d . 
```  
