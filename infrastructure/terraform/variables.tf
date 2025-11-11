variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "EC2 instance type for Windows VM"
  type        = string
  default     = "t3.medium"  # Minimum recommended for Windows + VS Code
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "windows-vscode-vm"
}

variable "key_name" {
  description = "Name of the EC2 key pair for RDP access"
  type        = string
  default     = ""  # Set this to your AWS key pair name
}

variable "allowed_rdp_cidr" {
  description = "CIDR blocks allowed to RDP to the instance"
  type        = list(string)
  default     = ["0.0.0.0/0"]  # SECURITY WARNING: Restrict this to your IP in production!
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 100  # Windows + VS Code + development tools need space
}
