#!/bin/bash

# Windows VM Deployment Script
# This script automates the deployment of the Windows development VM

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
TERRAFORM_DIR="$SCRIPT_DIR/../terraform"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Windows VM Deployment Script${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}"

# Check Terraform
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform is not installed${NC}"
    echo "Install from: https://www.terraform.io/downloads.html"
    exit 1
fi
echo -e "${GREEN}✓ Terraform found: $(terraform version -json | grep -o '"terraform_version":"[^"]*' | cut -d'"' -f4)${NC}"

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED}Error: AWS CLI is not installed${NC}"
    echo "Install from: https://aws.amazon.com/cli/"
    exit 1
fi
echo -e "${GREEN}✓ AWS CLI found${NC}"

# Check AWS credentials
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${RED}Error: AWS credentials not configured${NC}"
    echo "Run: aws configure"
    exit 1
fi
echo -e "${GREEN}✓ AWS credentials configured${NC}"

# Check if terraform.tfvars exists
cd "$TERRAFORM_DIR"
if [ ! -f "terraform.tfvars" ]; then
    echo -e "${YELLOW}Warning: terraform.tfvars not found${NC}"
    echo "Creating from example..."
    cp terraform.tfvars.example terraform.tfvars
    echo -e "${RED}Please edit terraform.tfvars with your configuration!${NC}"
    echo "Required: key_name, allowed_rdp_cidr"
    exit 1
fi

echo ""
echo -e "${GREEN}Prerequisites check passed!${NC}"
echo ""

# Initialize Terraform
echo -e "${YELLOW}Initializing Terraform...${NC}"
terraform init

echo ""
echo -e "${YELLOW}Planning deployment...${NC}"
terraform plan -out=tfplan

echo ""
echo -e "${YELLOW}Ready to deploy!${NC}"
echo "This will create:"
echo "  - Windows Server 2022 EC2 instance"
echo "  - Security group with RDP access"
echo "  - Elastic IP"
echo "  - EBS volume (100 GB)"
echo ""
echo "Estimated time: 10-15 minutes"
echo "Estimated cost: ~\$38/month (t3.medium)"
echo ""

read -p "Continue with deployment? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo -e "${YELLOW}Deployment cancelled${NC}"
    rm -f tfplan
    exit 0
fi

echo ""
echo -e "${GREEN}Starting deployment...${NC}"
terraform apply tfplan

rm -f tfplan

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Get outputs
INSTANCE_ID=$(terraform output -raw instance_id)
PUBLIC_IP=$(terraform output -raw instance_public_ip)
REGION=$(terraform output -json connection_info | grep -o '"rdp_address":"[^"]*' | cut -d'"' -f4)

echo -e "${GREEN}Instance Details:${NC}"
echo "  Instance ID: $INSTANCE_ID"
echo "  Public IP: $PUBLIC_IP"
echo "  Region: $REGION"
echo ""

echo -e "${YELLOW}Next Steps:${NC}"
echo ""
echo "1. Wait 5 minutes for Windows to initialize"
echo ""
echo "2. Get Administrator password:"
echo "   aws ec2 get-password-data \\"
echo "     --instance-id $INSTANCE_ID \\"
echo "     --priv-launch-key /path/to/your-key.pem \\"
echo "     --query 'PasswordData' \\"
echo "     --output text | base64 --decode"
echo ""
echo "3. Connect via RDP:"
echo "   Address: $PUBLIC_IP"
echo "   Username: Administrator"
echo "   Password: (from step 2)"
echo ""
echo "4. Check installation log on VM:"
echo "   C:\\provision-log.txt"
echo ""

echo -e "${GREEN}Deployment successful!${NC}"
