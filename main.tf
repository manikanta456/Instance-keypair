############################################
# AWS Provider
############################################

provider "aws" {
  region = "ap-south-1"
}

############################################
# Generate SSH Key
############################################

resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

############################################
# Save PEM file locally
############################################

resource "local_file" "pem_file" {
  content  = tls_private_key.ssh_key.private_key_pem
  filename = "terraform-key.pem"
}

############################################
# Upload Public Key to AWS
############################################

resource "aws_key_pair" "terraform_key" {
  key_name   = "terraform-key"
  public_key = tls_private_key.ssh_key.public_key_openssh
}

############################################
# Get Existing Security Group
############################################

data "aws_security_group" "demo_sg" {
  name = "demo-sg"
}

############################################
# Get Existing Subnet
############################################

data "aws_subnet" "demo_subnet" {
  filter {
    name   = "tag:Name"
    values = ["demo-subnet"]
  }
}

############################################
# Create EC2 Instance
############################################

resource "aws_instance" "webb" {

  ami           = "ami-0f559c3642608c138"
  instance_type = "t3.micro"

  key_name = aws_key_pair.terraform_key.key_name

  subnet_id = data.aws_subnet.demo_subnet.id

  vpc_security_group_ids = [
    data.aws_security_group.demo_sg.id
  ]

  tags = {
    Name = "terraform-ec2-webb"
  }
}

############################################
# Output Public IP
############################################

output "instance_public_ip" {
  value = aws_instance.webb.public_ip
}