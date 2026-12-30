variable "name_prefix" {
  description = "Prefix used for VPC and subnet resource names"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_cidr" {
  description = "CIDR block for the private subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Optional availability zone for the private subnet"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default     = {}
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

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.0.0/24"
}
