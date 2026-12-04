source "amazon-ebs" "fake-service" {
  ami_name      = "${var.owner}-fake-service-no-ssm-agent-{{timestamp}}"
  region        = var.aws_region
  instance_type = var.aws_instance_type
  tags = {
    Name    = "${var.owner}-fake-service-no-ssm-agent"
    Service = "fake-service"
  }
  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
    }
    owners      = ["099720109477"]
    most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = [
    "source.amazon-ebs.fake-service"
  ]

  provisioner "file" {
    source      = "fake-service.service"
    destination = "/tmp/fake-service.service"
  }

  provisioner "shell" {
    inline = [
      "sleep 10",
      "sudo snap remove amazon-ssm-agent",
      "sudo apt-get update -y && sudo apt-get install -y curl unzip",
      "curl -sSL https://github.com/nicholasjackson/fake-service/releases/download/v0.26.2/fake_service_linux_amd64.zip -o /tmp/fake_service.zip",
      "unzip -o /tmp/fake_service.zip -d /tmp/fake_service",
      "sudo mv /tmp/fake_service/fake-service /usr/local/bin/fake-service",
      "sudo chmod +x /usr/local/bin/fake-service",
      "rm -rf /tmp/fake_service /tmp/fake_service.zip",
      "sudo install -d -m 0755 /etc/fake-service",
      "sudo touch /etc/fake-service/fake-service.env",
      "sudo install -m 0644 /tmp/fake-service.service /etc/systemd/system/fake-service.service",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable fake-service.service"
    ]
  }
}