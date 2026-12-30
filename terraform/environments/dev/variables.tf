variable "aws_region" {
  description = "AWS region for the dev environment"
  type        = string
  default     = "ap-south-1"
}

variable "name_prefix" {
  description = "Prefix used for dev environment resource names"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the dev VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the dev private subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the dev public subnet"
  type        = string
  default     = "10.0.0.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the dev private subnet"
  type        = string
  default     = "ap-south-1a"
}

variable "private_subnet_count" {
  description = "Number of private subnets to create"
  type        = number
  default     = 1

  validation {
    condition     = var.private_subnet_count >= 1
    error_message = "private_subnet_count must be at least 1."
  }
}

variable "ec2_servers" {
  description = "Configuration for three private EC2 servers and one public jump server"
  type = list(object({
    name             = string
    instance_type    = string
    ami_id           = optional(string)
    key_name         = optional(string)
    subnet_type      = optional(string)
    subnet_index     = optional(number)
    root_volume_size = optional(number)
    user_data        = optional(string)
    public_ip        = optional(bool)
  }))
  default = [
    {
      name             = "jenkins-master"
      instance_type    = "t3.medium"
      root_volume_size = 30
      subnet_type      = "private"
      subnet_index     = 0
    },
    {
      name             = "jenkins-build-node"
      instance_type    = "t3.large"
      root_volume_size = 100
      subnet_type      = "private"
      subnet_index     = 0
    },
    {
      name             = "sonarqube-server"
      instance_type    = "t3.large"
      root_volume_size = 50
      subnet_type      = "private"
      subnet_index     = 0
    },
    {
      name             = "jump-server"
      instance_type    = "t3.micro"
      root_volume_size = 20
      subnet_type      = "public"
      subnet_index     = 0
      public_ip        = true
    }
  ]

  validation {
    condition     = length([for server in var.ec2_servers : server if try(server.subnet_type, "private") == "private"]) == 3
    error_message = "ec2_servers must contain exactly three instances in the private subnet."
  }

  validation {
    condition     = length([for server in var.ec2_servers : server if try(server.subnet_type, "private") == "public"]) == 1
    error_message = "ec2_servers must contain exactly one jump server in the public subnet."
  }

  validation {
    condition = alltrue([
      for server in var.ec2_servers :
      contains(["private", "public"], try(server.subnet_type, "private"))
    ])
    error_message = "subnet_type must be either private or public."
  }
}

variable "ec2_key_name" {
  description = "Optional EC2 key pair name"
  type        = string
  default     = null
}

variable "ec2_ami_id" {
  description = "Ubuntu AMI ID for ap-south-1."
  type        = string
  default     = "ami-0a1056a704e3bdaee"
}

variable "ec2_ssh_ingress_cidrs" {
  description = "CIDR ranges allowed to connect to EC2 port 22"
  type        = list(string)
  default     = []
}

variable "ec2_root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
  default     = 20
}
