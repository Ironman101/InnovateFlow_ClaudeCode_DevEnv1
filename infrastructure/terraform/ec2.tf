# Data source to get the latest Windows Server 2022 AMI
data "aws_ami" "windows_2022" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Security Group for Windows VM
resource "aws_security_group" "windows_vm_sg" {
  name        = "${var.instance_name}-sg"
  description = "Security group for Windows development VM with VS Code"

  # RDP access
  ingress {
    description = "RDP access"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = var.allowed_rdp_cidr
  }

  # WinRM for remote management (optional)
  ingress {
    description = "WinRM HTTPS"
    from_port   = 5986
    to_port     = 5986
    protocol    = "tcp"
    cidr_blocks = var.allowed_rdp_cidr
  }

  # Outbound internet access
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.instance_name}-sg"
  }
}

# Windows EC2 Instance
resource "aws_instance" "windows_vm" {
  ami           = data.aws_ami.windows_2022.id
  instance_type = var.instance_type
  key_name      = var.key_name != "" ? var.key_name : null

  vpc_security_group_ids = [aws_security_group.windows_vm_sg.id]

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  user_data = templatefile("${path.module}/user_data.ps1", {
    instance_name = var.instance_name
  })

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = {
    Name = var.instance_name
  }
}

# Elastic IP for static public IP (optional but recommended)
resource "aws_eip" "windows_vm_eip" {
  instance = aws_instance.windows_vm.id
  domain   = "vpc"

  tags = {
    Name = "${var.instance_name}-eip"
  }
}
