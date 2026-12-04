#########################
# Amazon Linux 2023 AMI
#########################

data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

##########################
# Diagnostic EC2 Instance
###########################

resource "aws_instance" "diagnostic" {
  ami           = data.aws_ssm_parameter.amazon_linux.value
  instance_type = "t3.micro"

  subnet_id = aws_subnet.destination_private[0].id

  vpc_security_group_ids = [
    aws_security_group.diagnostic.id
  ]

  associate_public_ip_address = false
  iam_instance_profile        = var.ssm_instance_profile_name

  monitoring    = true
  ebs_optimized = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "disabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 10
    encrypted             = true
    delete_on_termination = true
  }

  user_data = <<-EOF
    #!/bin/bash
    systemctl enable amazon-ssm-agent
    systemctl start amazon-ssm-agent
  EOF

  user_data_replace_on_change = true

  tags = {
    Name          = "dms-diagnostic-instance"
    Purpose       = "Database-Connectivity-Testing"
    MigrationRole = "Diagnostic"
  }
}