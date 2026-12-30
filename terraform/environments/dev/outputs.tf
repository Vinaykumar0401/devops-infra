output "vpc_id" {
  description = "ID of the dev VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the dev VPC"
  value       = module.vpc.vpc_cidr_block
}

output "private_subnet_id" {
  description = "ID of the dev private subnet"
  value       = module.vpc.private_subnet_id
}

output "private_subnet_ids" {
  description = "IDs of the dev private subnets"
  value       = module.vpc.private_subnet_ids
}

output "private_route_table_id" {
  description = "ID of the dev private route table"
  value       = module.vpc.private_route_table_id
}

output "ec2_instance_ids" {
  description = "IDs of all EC2 instances"
  value       = module.ec2.instance_ids
}

output "ec2_private_ips" {
  description = "Private IP addresses of all EC2 instances"
  value       = module.ec2.private_ips
}

output "ec2_public_ips" {
  description = "Public IP addresses of the EC2 instances"
  value       = module.ec2.public_ips
}

output "ec2_security_group_id" {
  description = "Security group ID for the EC2 servers"
  value       = module.ec2.security_group_id
}

output "public_subnet_id" {
  description = "ID of the dev public subnet"
  value       = module.vpc.public_subnet_id
}
