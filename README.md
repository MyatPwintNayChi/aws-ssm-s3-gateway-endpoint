# AWS SSM Session Manager with S3 Gateway Endpoint

## About

`aws-ssm-s3-gateway` is a private AWS lab for running EC2 workloads without public IP addresses or SSH access. Terraform provisions the VPC, private subnets, VPC endpoints, IAM permissions, security groups, and three service instances. Packer builds the shared Ubuntu AMI with the fake-service binary and systemd unit; Terraform user data supplies each instance's environment configuration and installs the SSM Agent through the S3 gateway endpoint.

The instances are managed and accessed through AWS Systems Manager Session Manager.

## Architecture

The services run in separate private subnets and forward requests through this chain:

| Instance         | Port | Upstream          |
| ---------------- | ---: | ----------------- |
| Customer profile | 9091 | Account on 9092   |
| Account          | 9092 | Statement on 9093 |
| Statement        | 9093 | None              |

The VPC has interface endpoints for `ssm`, `ssmmessages`, and `ec2messages`, plus an S3 gateway endpoint used to download the SSM Agent package. The instance security group permits HTTPS to the endpoints and service traffic between the instances on ports 9091-9093. No SSH access is configured.

At launch, user data writes `/etc/fake-service/fake-service.env`, restarts `fake-service.service`, and installs and starts the SSM Agent. The image removes the preinstalled SSM Agent, so the instance needs access to the S3 gateway endpoint for this installation to complete.

## Prerequisites

- Terraform 1.12 or later and AWS provider 6.x or later.
- Packer with the HashiCorp Amazon plugin.
- AWS credentials with permissions to build AMIs and manage EC2, VPC, IAM, and VPC endpoints.
- AWS CLI and the Session Manager plugin for connecting to instances.

The defaults use `ap-southeast-1`. Terraform currently searches for the fake-service AMI under AWS account `949228118267` with the name pattern `*-fake-service-no-ssm-agent-*`. Build or copy the AMI into that account and region, or update the owner filter to match your setup.

## Build The AMI

From the repository root:

```sh
cd amis
packer plugins install github.com/hashicorp/amazon
packer validate -var-file="variables.pkrvars.hcl" .
packer build -var-file="variables.pkrvars.hcl" .
```

The Packer directory contains templates for the individual services as well as the shared `fake-service` image used by Terraform. The build uses the owner and AWS region configured in `variables.pkrvars.hcl`.

## Deploy

From the repository root:

```sh
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Review the plan before applying. Each EC2 instance has `user_data_replace_on_change = true`; a user-data change causes that instance to be replaced.

## Connect With Session Manager

After deployment, print the generated session commands:

```sh
terraform output session_manager_commands
```

Run the command for the instance you want to access. For example:

```sh
aws ssm start-session --target "$(terraform output -json instance_ids | jq -r '.instance01')" --region ap-southeast-1
```

An instance must be running, have the SSM Agent installed and registered, and have access to the SSM interface endpoints. If it is not online in Systems Manager, inspect `/var/log/user-data.log` and the `fake-service.service` journal after connecting through another available method.

## Useful Checks

```sh
aws ssm describe-instance-information --region ap-southeast-1
sudo systemctl status fake-service.service
sudo journalctl -u fake-service.service --no-pager
cat /etc/fake-service/fake-service.env
```

The SSM Agent download URL in user data is currently hard-coded to `ap-southeast-1`; update it if deploying to another region.

## Screenshots

### Fake-Service Request Chain

The dashboard shows a request to customer profile forwarding through account to statement.

![Fake-service dashboard showing the customer-profile, account, and statement request chain](images/fake_service.png)

### AWS Resources

The shared fake-service AMI and the network endpoints used by the private instances:

![Fake-service AMI in EC2](images/ami.png)

![SSM interface endpoints and S3 gateway endpoint](images/endpoints.png)

The deployed EC2 instances and their Systems Manager managed-node status:

![Three running private EC2 instances](images/instances.png)

![Three instances online as Systems Manager managed nodes](images/managed_nodes.png)

Terraform exposes the instance IDs and ready-to-run Session Manager commands:

![Terraform apply outputs with instance IDs and Session Manager commands](images/outputs.png)

### Session Manager Checks

The screenshots show successful sessions to the account, customer-profile, and statement instances. The customer-profile request response includes the downstream account and statement calls.

![Session Manager connection to the account instance](images/aws_ssm_account.png)

![Customer-profile request showing the upstream account and statement responses](images/aws_ssm_customerprofile.png)

![Session Manager connection to the statement instance](images/aws_ssm_statement.png)
