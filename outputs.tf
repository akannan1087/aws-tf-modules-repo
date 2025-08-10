# outputs.tf


# Output the ID of the VPC
output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "instance_id" {
  value = module.ec2.id
}

output "elastic_ip" {
  value = aws_eip.this.public_ip
}
