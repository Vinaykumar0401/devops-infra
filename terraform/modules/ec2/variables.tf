variable "name_prefix" {
  description = "Prefix used for EC2 resource names"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC containing the private subnets"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs in which to create the servers"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 1
    error_message = "At least one private subnet ID must be provided."
  }
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for internet-accessible EC2 servers"
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.public_subnet_ids) >= 1
    error_message = "At least one public subnet ID must be provided."
  }
}

variable "servers" {
  description = "Per-server EC2 configurations"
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

  validation {
    condition     = length(var.servers) >= 1
    error_message = "At least one server configuration must be provided."
  }

  validation {
    condition     = length(distinct([for server in var.servers : server.name])) == length(var.servers)
    error_message = "Each server name must be unique."
  }

}

variable "ami_id" {
  description = "Optional default AMI ID used when a server does not specify ami_id."
  type        = string
  default     = null
}

variable "key_name" {
  description = "Optional EC2 key pair name"
  type        = string
  default     = null
}

variable "ssh_ingress_cidrs" {
  description = "CIDR ranges allowed to connect to port 22"
  type        = list(string)
  default     = []
}

variable "root_volume_size" {
  description = "Root EBS volume size in GiB"
  type        = number
  default     = 20
}

variable "user_data" {
  description = "Optional EC2 user data script"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to EC2 resources"
  type        = map(string)
  default     = {}
}
