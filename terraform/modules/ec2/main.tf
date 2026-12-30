resource "aws_security_group" "this" {
  name        = "${var.name_prefix}-ec2-sg"
  description = "Security group for private EC2 instances"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ssh_ingress_cidrs

    content {
      description = "SSH access"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-ec2-sg"
    },
  )
}

resource "aws_iam_role" "this" {
  name = "${var.name_prefix}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.name_prefix}-ec2-profile"
  role = aws_iam_role.this.name
}

resource "aws_instance" "this" {
  for_each = { for server in var.servers : server.name => server }

  ami                         = try(each.value.ami_id, null) != null ? each.value.ami_id : var.ami_id
  instance_type               = each.value.instance_type
  subnet_id                   = try(each.value.subnet_type, "private") == "public" ? var.public_subnet_ids[coalesce(try(each.value.subnet_index, null), 0)] : var.private_subnet_ids[coalesce(try(each.value.subnet_index, null), 0)]
  vpc_security_group_ids      = [aws_security_group.this.id]
  key_name                    = try(each.value.key_name, var.key_name)
  iam_instance_profile        = aws_iam_instance_profile.this.name
  associate_public_ip_address = coalesce(try(each.value.public_ip, null), false)
  user_data                   = try(each.value.user_data, var.user_data)

  root_block_device {
    volume_size           = try(each.value.root_volume_size, var.root_volume_size)
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  lifecycle {
    precondition {
      condition = try(each.value.ami_id, null) != null || var.ami_id != null
      error_message = "Set ami_id in ec2_servers or set ec2_ami_id to an Ubuntu AMI ID for ap-south-1."
    }

    precondition {
      condition = (
        try(each.value.subnet_type, "private") == "public"
        ? coalesce(try(each.value.subnet_index, null), 0) >= 0 && coalesce(try(each.value.subnet_index, null), 0) < length(var.public_subnet_ids)
        : coalesce(try(each.value.subnet_index, null), 0) >= 0 && coalesce(try(each.value.subnet_index, null), 0) < length(var.private_subnet_ids)
      )
      error_message = "subnet_index must refer to an existing subnet."
    }
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-${each.value.name}"
    },
  )
}
