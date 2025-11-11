# InnovateFlow - AWS Windows Development VM

This repository contains Infrastructure as Code (IaC) for deploying a Windows Server 2022 VM with VS Code and development tools on AWS.

## 🎯 Features

- **Windows Server 2022** - Latest stable Windows Server
- **Visual Studio Code** - Pre-installed with popular extensions
- **Development Tools**:
  - Git
  - .NET SDK
  - Node.js & npm
  - Python
  - Chrome Browser
  - 7zip
- **Security**:
  - Encrypted EBS volumes
  - Security groups with configurable RDP access
  - IMDSv2 enforced
- **Elastic IP** - Static public IP address

## 📋 Prerequisites

1. **AWS Account** with appropriate permissions
2. **AWS CLI** configured with credentials
3. **Terraform** >= 1.0 installed
4. **EC2 Key Pair** created in your AWS region

### Install Terraform

**macOS:**
```bash
brew install terraform
```

**Linux:**
```bash
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

**Windows:**
Download from [terraform.io](https://www.terraform.io/downloads.html)

### Configure AWS CLI

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Enter your default region (e.g., us-east-1)
# Enter output format (json)
```

### Create EC2 Key Pair

```bash
# Create a new key pair
aws ec2 create-key-pair --key-name windows-vm-key --query 'KeyMaterial' --output text > windows-vm-key.pem

# Set proper permissions (Linux/macOS)
chmod 400 windows-vm-key.pem
```

## 🚀 Deployment

### Step 1: Configure Variables

```bash
cd infrastructure/terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update:
- `key_name` - Your EC2 key pair name
- `allowed_rdp_cidr` - Your IP address (get it from `curl ifconfig.me`)
- Other variables as needed

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Review the Plan

```bash
terraform plan
```

### Step 4: Deploy

```bash
terraform apply
```

Type `yes` when prompted. Deployment takes approximately 10-15 minutes.

### Step 5: Get Connection Information

```bash
terraform output
```

## 🔐 Connecting to Your Windows VM

### Get Administrator Password

The Windows Administrator password is encrypted with your EC2 key pair. Retrieve it using:

```bash
aws ec2 get-password-data \
  --instance-id <INSTANCE_ID> \
  --priv-launch-key /path/to/your-key.pem \
  --region us-east-1 \
  --query 'PasswordData' \
  --output text | base64 --decode
```

**Note:** It takes 4-5 minutes after instance launch for the password to be available.

### Connect via RDP

**Windows:**
1. Open Remote Desktop Connection (mstsc)
2. Enter the public IP from `terraform output`
3. Username: `Administrator`
4. Password: Retrieved from previous step

**macOS:**
1. Install Microsoft Remote Desktop from App Store
2. Click "+" → "Add PC"
3. Enter the public IP
4. Username: `Administrator`
5. Password: Retrieved from previous step

**Linux:**
```bash
remmina  # Or any RDP client
```

## 📦 Installed Software

The VM comes pre-configured with:

| Software | Purpose |
|----------|---------|
| VS Code | Code editor with extensions |
| Git | Version control |
| .NET SDK | .NET development |
| Node.js | JavaScript runtime |
| Python | Python development |
| Chrome | Web browser |
| 7zip | File compression |

### VS Code Extensions

- PowerShell
- Python
- C#
- Azure Tools
- GitLens
- Prettier
- ESLint

## 💰 Cost Estimation

Approximate monthly costs (us-east-1):

| Resource | Type | Monthly Cost |
|----------|------|--------------|
| EC2 Instance | t3.medium | ~$30 |
| EBS Storage | 100 GB gp3 | ~$8 |
| Elastic IP | When instance running | $0 |
| **Total** | | **~$38/month** |

💡 **Cost Saving Tips:**
- Stop the instance when not in use (no EC2 charges, only storage)
- Use smaller instance type for light workloads (t3.small ~$15/month)
- Remove Elastic IP if not needed

## 🛠️ Management Commands

### Stop the VM (save costs)
```bash
aws ec2 stop-instances --instance-ids <INSTANCE_ID>
```

### Start the VM
```bash
aws ec2 start-instances --instance-ids <INSTANCE_ID>
```

### Check VM Status
```bash
aws ec2 describe-instances --instance-ids <INSTANCE_ID> --query 'Reservations[0].Instances[0].State.Name'
```

### Destroy Infrastructure
```bash
cd infrastructure/terraform
terraform destroy
```

## 🔒 Security Best Practices

1. **Restrict RDP Access**
   - Update `allowed_rdp_cidr` to your specific IP
   - Never use `0.0.0.0/0` in production

2. **Change Administrator Password**
   - Change the default password after first login
   - Use a strong, unique password

3. **Enable Windows Firewall**
   - Configure Windows Firewall rules
   - Only allow necessary ports

4. **Keep Software Updated**
   - Regularly update Windows
   - Update installed development tools

5. **Use AWS Security Hub**
   - Enable Security Hub for compliance monitoring
   - Review security findings regularly

## 📝 Customization

### Change Instance Type

Edit `terraform.tfvars`:
```hcl
instance_type = "t3.large"  # More powerful instance
```

### Add More Software

Edit `infrastructure/terraform/user_data.ps1` and add Chocolatey packages:
```powershell
choco install docker-desktop -y
choco install terraform -y
```

### Install Additional VS Code Extensions

Add to the `$extensions` array in `user_data.ps1`:
```powershell
$extensions = @(
    "ms-vscode.powershell",
    "your-extension-id"
)
```

## 🐛 Troubleshooting

### Can't Connect via RDP
- Check security group allows your IP
- Verify instance is running: `aws ec2 describe-instances`
- Wait 5 minutes after launch for Windows to initialize

### Password Not Available
- Wait 4-5 minutes after instance launch
- Check instance has a key pair associated
- Verify you're using the correct private key file

### Software Not Installed
- Check `C:\provision-log.txt` on the VM
- User data script runs on first boot only
- Re-run manually or create new instance

## 📚 Additional Resources

- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [VS Code Documentation](https://code.visualstudio.com/docs)
- [Windows Server Documentation](https://docs.microsoft.com/windows-server/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is open source and available under the MIT License.

## 💡 Support

For issues or questions:
1. Check the Troubleshooting section
2. Review AWS CloudWatch logs
3. Open an issue in this repository
