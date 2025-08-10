# AMI ID for the EC2 instance (e.g., Amazon Linux 2)
# Find a suitable AMI ID for your chosen region.
variable "ami_id" {
  description = "The AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0a7d80731ae1b2435"
}

variable "project" {
  description = "Project/name prefix for resources"
  type        = string
  default     = "demo"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

variable "ssh_ingress_cidr" {
  description = "CIDR allowed for SSH (e.g., your IP /32)"
  type        = string
  default     = "0.0.0.0/0" # change to your IP, e.g. "203.0.113.5/32"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {
    Terraform = "true"
    Owner     = "devops-coach"
    Env       = "dev"
  }
}

