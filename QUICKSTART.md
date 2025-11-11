# Quick Start Guide - Windows VM with VS Code

Get your Windows development VM running in AWS in 5 minutes!

## ⚡ Quick Deploy

### 1. Prerequisites Check

Ensure you have:
- [ ] AWS Account
- [ ] AWS CLI installed and configured (`aws configure`)
- [ ] Terraform installed
- [ ] EC2 Key Pair created

### 2. One-Time Setup

```bash
# Clone or navigate to this repository
cd InnovateFlow_ClaudeCode_DevEnv1/infrastructure/terraform

# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit the configuration
nano terraform.tfvars  # or your preferred editor
```

**Required edits in terraform.tfvars:**
```hcl
# Your AWS key pair name (create one if needed)
key_name = "your-key-pair-name"

# Your IP address for RDP access (get it: curl ifconfig.me)
allowed_rdp_cidr = ["YOUR.IP.ADDRESS/32"]
```

### 3. Deploy

**Option A: Automated Script**
```bash
cd infrastructure/scripts
./deploy.sh
```

**Option B: Manual Terraform**
```bash
cd infrastructure/terraform
terraform init
terraform plan
terraform apply
```

### 4. Get Your Password

Wait 5 minutes after deployment, then:

```bash
aws ec2 get-password-data \
  --instance-id $(terraform output -raw instance_id) \
  --priv-launch-key /path/to/your-key.pem \
  --query 'PasswordData' \
  --output text | base64 --decode
```

### 5. Connect

1. Get the IP address:
   ```bash
   terraform output instance_public_ip
   ```

2. Open RDP client:
   - **Address:** The IP from step 1
   - **Username:** `Administrator`
   - **Password:** Password from step 4

3. Wait for software installation (check `C:\provision-log.txt`)

## 🎉 You're Ready!

Your Windows VM now has:
- ✅ Visual Studio Code
- ✅ Git
- ✅ .NET SDK
- ✅ Node.js
- ✅ Python
- ✅ Chrome

## 💰 Cost Management

**Save money when not using:**
```bash
# Stop the instance (no compute charges, only storage ~$8/month)
aws ec2 stop-instances --instance-ids $(terraform output -raw instance_id)

# Start when needed
aws ec2 start-instances --instance-ids $(terraform output -raw instance_id)
```

**Destroy everything:**
```bash
cd infrastructure/terraform
terraform destroy
```

## 🆘 Troubleshooting

| Problem | Solution |
|---------|----------|
| Can't get password | Wait 5 minutes after launch |
| RDP connection refused | Check security group allows your IP |
| Software not installed | Check `C:\provision-log.txt` on the VM |
| Terraform errors | Run `terraform init` again |

## 📖 Need More Help?

See the full [README.md](README.md) for:
- Detailed configuration options
- Security best practices
- Customization guide
- Cost optimization tips

## 🔗 Quick Links

- [Create EC2 Key Pair](https://console.aws.amazon.com/ec2/home#KeyPairs)
- [Check Your IP](https://ifconfig.me)
- [AWS Free Tier](https://aws.amazon.com/free/)
- [Terraform Documentation](https://www.terraform.io/docs)

---

**Estimated Time:** 15 minutes (including AWS provisioning)
**Estimated Cost:** ~$38/month (t3.medium) or ~$15/month (t3.small)
