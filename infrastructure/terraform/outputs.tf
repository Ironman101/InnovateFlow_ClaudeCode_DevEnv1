output "instance_id" {
  description = "ID of the Windows EC2 instance"
  value       = aws_instance.windows_vm.id
}

output "instance_public_ip" {
  description = "Public IP address of the Windows VM"
  value       = aws_eip.windows_vm_eip.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the Windows VM"
  value       = aws_instance.windows_vm.private_ip
}

output "instance_ami" {
  description = "AMI ID used for the Windows VM"
  value       = data.aws_ami.windows_2022.id
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.windows_vm_sg.id
}

output "rdp_connection_command" {
  description = "Command to retrieve Windows Administrator password"
  value       = "aws ec2 get-password-data --instance-id ${aws_instance.windows_vm.id} --priv-launch-key /path/to/your-key.pem --region ${var.aws_region}"
}

output "connection_info" {
  description = "Information for connecting to the Windows VM"
  value = {
    rdp_address = aws_eip.windows_vm_eip.public_ip
    rdp_port    = 3389
    username    = "Administrator"
  }
}
