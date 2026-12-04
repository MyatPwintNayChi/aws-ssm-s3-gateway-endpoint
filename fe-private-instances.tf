data "aws_ami" "fake_service_ami" {
  most_recent = true
  owners      = ["949228118267"] # Owned by me

  filter {
    name   = "name"
    values = ["*-fake-service-no-ssm-agent-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}


#############################################################
# Customer Profile Private Instance 
#############################################################

resource "aws_instance" "customer_profile_private_instance" {
  ami                         = data.aws_ami.fake_service_ami.id
  instance_type               = var.fe_instance_type
  subnet_id                   = aws_subnet.frontend_private_subnet01.id
  iam_instance_profile        = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.session_manager_sg.id]
  user_data_replace_on_change = true

  user_data_base64 = base64encode(<<-EOF
#!/bin/bash
set -e

exec > /var/log/user-data.log 2>&1

install -d -m 0755 /etc/fake-service
cat > /etc/fake-service/fake-service.env <<'ENVEOF'
NAME=customer-profile-svc
MESSAGE="HelloCloudBank | Retail Banking | customer-profile-svc"
LISTEN_ADDR=0.0.0.0:9091
UPSTREAM_URIS=http://${aws_instance.account_private_instance.private_ip}:9092
ENVEOF
systemctl enable fake-service.service
systemctl restart fake-service.service

wget -qO /tmp/amazon-ssm-agent.deb https://s3.ap-southeast-1.amazonaws.com/amazon-ssm-ap-southeast-1/latest/debian_amd64/amazon-ssm-agent.deb
dpkg -i /tmp/amazon-ssm-agent.deb
systemctl enable --now amazon-ssm-agent
rm -f /tmp/amazon-ssm-agent.deb
EOF
  )

  tags = {
    Name        = "${var.customer_profile_prefix}-private-instance01"
    environment = "${var.frontend_environment}"
  }
}

#############################################################
# Account Private Instance
#############################################################

resource "aws_instance" "account_private_instance" {
  ami                         = data.aws_ami.fake_service_ami.id
  instance_type               = var.fe_instance_type
  subnet_id                   = aws_subnet.frontend_private_subnet02.id
  iam_instance_profile        = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.session_manager_sg.id]
  user_data_replace_on_change = true

  user_data_base64 = base64encode(<<-EOF
#!/bin/bash
set -e

exec > /var/log/user-data.log 2>&1

install -d -m 0755 /etc/fake-service
cat > /etc/fake-service/fake-service.env <<'ENVEOF'
NAME=account-svc
MESSAGE="HelloCloudBank | Retail Banking | account-svc"
LISTEN_ADDR=0.0.0.0:9092
UPSTREAM_URIS=http://${aws_instance.statement_private_instance.private_ip}:9093
ENVEOF
systemctl enable fake-service.service
systemctl restart fake-service.service

wget -qO /tmp/amazon-ssm-agent.deb https://s3.ap-southeast-1.amazonaws.com/amazon-ssm-ap-southeast-1/latest/debian_amd64/amazon-ssm-agent.deb
dpkg -i /tmp/amazon-ssm-agent.deb
systemctl enable --now amazon-ssm-agent
rm -f /tmp/amazon-ssm-agent.deb
EOF
  )

  tags = {
    Name        = "${var.account_prefix}-private-instance"
    environment = "${var.frontend_environment}"
  }
}

#############################################################
# Statement Private Instance
#############################################################
resource "aws_instance" "statement_private_instance" {
  ami                         = data.aws_ami.fake_service_ami.id
  instance_type               = var.fe_instance_type
  subnet_id                   = aws_subnet.frontend_private_subnet03.id
  iam_instance_profile        = aws_iam_instance_profile.session_manager_profile.name
  vpc_security_group_ids      = [aws_security_group.session_manager_sg.id]
  user_data_replace_on_change = true

  user_data_base64 = base64encode(<<-EOF
#!/bin/bash
set -e

exec > /var/log/user-data.log 2>&1

install -d -m 0755 /etc/fake-service
cat > /etc/fake-service/fake-service.env <<'ENVEOF'
NAME=statement-svc
MESSAGE="HelloCloudBank | Retail Banking | statement-svc"
LISTEN_ADDR=0.0.0.0:9093
ENVEOF
systemctl enable fake-service.service
systemctl restart fake-service.service

wget -qO /tmp/amazon-ssm-agent.deb https://s3.ap-southeast-1.amazonaws.com/amazon-ssm-ap-southeast-1/latest/debian_amd64/amazon-ssm-agent.deb
dpkg -i /tmp/amazon-ssm-agent.deb
systemctl enable --now amazon-ssm-agent
rm -f /tmp/amazon-ssm-agent.deb
EOF
  )

  tags = {
    Name        = "${var.statement_prefix}-private-instance03"
    environment = "${var.frontend_environment}"
  }
}
