output "instance_ids" {
  description = "IDs of the created EC2 instances"
  value       = { for name, instance in aws_instance.this : name => instance.id }
}

output "private_ips" {
  description = "Private IP addresses of the created EC2 instances"
  value       = { for name, instance in aws_instance.this : name => instance.private_ip }
}

output "public_ips" {
  description = "Public IP addresses of the created EC2 instances"
  value       = { for name, instance in aws_instance.this : name => instance.public_ip if instance.public_ip != null }
}

output "security_group_id" {
  description = "ID of the EC2 security group"
  value       = aws_security_group.this.id
}

output "instance_profile_name" {
  description = "Name of the EC2 IAM instance profile"
  value       = aws_iam_instance_profile.this.name
}
