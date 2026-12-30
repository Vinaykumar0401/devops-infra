module "vpc" {
  source = "../../modules/vpc"

  name_prefix          = var.name_prefix
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidr  = var.private_subnet_cidr
  public_subnet_cidr   = var.public_subnet_cidr
  availability_zone    = var.availability_zone
  private_subnet_count = var.private_subnet_count

  tags = {
    Environment = "dev"
  }
}

module "ec2" {
  source = "../../modules/ec2"

  name_prefix         = var.name_prefix
  vpc_id              = module.vpc.vpc_id
  private_subnet_ids  = module.vpc.private_subnet_ids
  public_subnet_ids   = [module.vpc.public_subnet_id]
  servers             = var.ec2_servers
  key_name            = var.ec2_key_name
  ami_id              = var.ec2_ami_id
  ssh_ingress_cidrs   = var.ec2_ssh_ingress_cidrs
  root_volume_size    = var.ec2_root_volume_size

  tags = {
    Environment = "dev"
  }
}
