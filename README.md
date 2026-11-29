# Azure Cloud Infrastructure Deployment and Management

A portfolio-ready Infrastructure-as-Code project that deploys a small Linux web server on Microsoft Azure using Terraform.

## What it creates

- Azure Resource Group
- Virtual Network and subnet
- Network Security Group (SSH restricted to your public IP/CIDR; HTTP open to the internet)
- Static Public IP
- Network Interface
- Ubuntu Linux Virtual Machine
- Azure Storage Account and private blob container
- Boot diagnostics using a private storage account container
- Azure Monitor diagnostic settings for the VM (Azure platform metrics are available in Metrics)

The VM uses cloud-init to install and start Nginx. After deployment, visit the VM's public IP in a browser to see a simple project landing page.

> This is an Azure infrastructure deployment project. It does not deploy Azure Stack HCI / Azure Local.

## Prerequisites

1. An Azure subscription (a student subscription may be eligible; check current Azure offers and quotas).
2. [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) installed.
3. [Terraform](https://developer.hashicorp.com/terraform/install) installed.
4. An SSH key pair. Create one if needed:
   ```bash
   ssh-keygen -t ed25519 -C "azure-infra-project"
   ```
   On Windows, run this in PowerShell or Git Bash. The default public key is usually `~/.ssh/id_ed25519.pub`.

## 1. Sign in to Azure

```bash
az login
az account list --output table
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
az account show --output table
```

## 2. Configure the project

Open a terminal in this project directory.

Copy the example variables file:

**PowerShell**
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

**macOS/Linux/Git Bash**
```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and set:
- `location`: an Azure region available to your subscription, such as `centralindia` or `southindia`.
- `admin_ssh_public_key`: the full contents of your SSH public key file.
- `allowed_ssh_cidr`: your public IP in CIDR format, for example `203.0.113.10/32`. Find your public IP using a trusted IP-check service. Do not use `0.0.0.0/0` for SSH.
- `admin_username`: a Linux username such as `azureuser`.

Example:
```hcl
location             = "centralindia"
project_name         = "azureinfra"
admin_username       = "azureuser"
admin_ssh_public_key = "ssh-ed25519 AAAA... your-key-comment"
allowed_ssh_cidr      = "203.0.113.10/32"
vm_size              = "Standard_B1s"
```

The example VM size is not guaranteed to be available in every region/subscription. If Azure reports a quota or SKU availability error, select a VM size available to your subscription.

## 3. Deploy

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Review the plan and type `yes` when Terraform asks for confirmation.

When deployment completes, Terraform prints the website URL and SSH command.

Open the `website_url` output in your browser. Nginx may take a minute or two to finish installing.

## 4. Connect to the VM

```bash
ssh -i ~/.ssh/id_ed25519 azureuser@<PUBLIC_IP>
```

Use the actual private key path and public IP from the Terraform outputs. On Windows PowerShell, the key path may be:
```powershell
ssh -i "$HOME\.ssh\id_ed25519" azureuser@<PUBLIC_IP>
```

Check the web server:
```bash
sudo systemctl status nginx
curl http://localhost
```

## 5. Verify in Azure Portal

In the Azure Portal, open the resource group created by this project and verify:
- Virtual machine is running.
- VNet and subnet exist.
- NSG rules restrict SSH to your configured CIDR.
- Storage account and private container exist.
- VM metrics are visible under **Monitoring > Metrics**.

## 6. Clean up resources

Azure resources can incur charges while they exist, even if the VM is idle. When finished, destroy the resources:

```bash
terraform destroy
```

Review the plan and type `yes`. Confirm the resource group is removed in the Azure Portal.

## Project structure

```text
azure-cloud-infrastructure-project/
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
├── cloud-init.yaml
├── terraform.tfvars.example
├── versions.tf
└── .gitignore
```

## Security notes

- SSH is restricted to `allowed_ssh_cidr`; keep it set to your own public IP with `/32` for IPv4.
- Do not commit `terraform.tfvars`, private SSH keys, state files, or credentials.
- The storage container is private.
- The VM is intentionally a learning/demo web server. For production, add HTTPS with a managed certificate, stronger network segmentation, backup, patching, alerting, and a hardened access design.
- Do not put secrets in cloud-init or source control.

## Troubleshooting

- **Quota/SKU error:** choose a VM SKU supported by your subscription and region.
- **Region unavailable:** change `location` to a region enabled for your subscription.
- **SSH timeout:** verify the VM is running, your current public IP matches `allowed_ssh_cidr`, and TCP 22 is allowed by the NSG.
- **Website not loading immediately:** wait for cloud-init to finish, then SSH in and run `cloud-init status --long` and `sudo systemctl status nginx`.
- **Terraform authentication error:** run `az login` and confirm the correct subscription with `az account show`.

## Resume bullet (use after successful deployment)

**Azure Cloud Infrastructure Deployment and Management | Terraform, Microsoft Azure, Linux**
- Provisioned Azure infrastructure using Terraform, including a Linux virtual machine, virtual network, subnet, network security group, public IP, and storage account.
- Configured SSH access restrictions and deployed an Nginx web server using cloud-init.
- Verified VM connectivity and service health, reviewed Azure Monitor metrics, and documented deployment and cleanup procedures.
