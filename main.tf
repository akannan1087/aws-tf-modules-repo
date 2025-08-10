terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_availability_zones" "available" {}

# Latest Amazon Linux 2023 AMI (x86_64)
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# VPC (public-only, single AZ)
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.project}-vpc"
  cidr = var.vpc_cidr

  azs             = [data.aws_availability_zones.available.names[0]]
  public_subnets  = [var.public_subnet_cidr]
  enable_nat_gateway        = false
  map_public_ip_on_launch   = true

  tags = var.tags
}

# Security Group (SSH from your CIDR, HTTP open)
module "sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${var.project}-sg"
  description = "Allow SSH from my CIDR and HTTP from anywhere"
  vpc_id      = module.vpc.vpc_id

  ingress_with_cidr_blocks = [
    {
      rule        = "ssh-tcp"
      cidr_blocks = var.ssh_ingress_cidr
      description = "SSH"
    },
    {
      rule        = "http-80-tcp"
      cidr_blocks = "0.0.0.0/0"
      description = "HTTP"
    }
  ]

  egress_rules = ["all-all"]
  tags         = var.tags
}

# EC2 instance (no public IP — we’ll attach an EIP)
module "ec2" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 5.0"

  name                        = "${var.project}-ec2"
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = module.vpc.public_subnets[0]
  vpc_security_group_ids      = [module.sg.security_group_id]
  associate_public_ip_address = false
  key_name                    = var.key_name
  user_data                   = file("${path.module}/userdata.sh")

  tags = var.tags
}

# Elastic IP (for the instance in the VPC)
resource "aws_eip" "this" {
  domain   = "vpc"
  instance = module.ec2.id
  tags     = merge(var.tags, { Name = "${var.project}-eip" })
}

