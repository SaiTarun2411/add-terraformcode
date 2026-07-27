# Azure Linux VM with Terraform

This project creates a small Ubuntu 22.04 LTS virtual machine in Azure with:

- A resource group, virtual network, and subnet
- A static public IP address
- A network security group allowing SSH only from a configured CIDR
- An SSH-key-only Linux VM with boot diagnostics

## Prerequisites

- Terraform 1.6 or newer
- Azure CLI
- An Azure subscription
- An SSH key pair

## Deploy

Authenticate to Azure:

```bash
az login
az account set --subscription "<subscription-id>"
```

Create a key if you do not already have one:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519
```

Copy the example variables and edit the values. Set `allowed_ssh_cidr` to your
public IP with a `/32` suffix.

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

After deployment, Terraform prints the VM's public IP and an SSH command.

## Remove the resources

```bash
terraform destroy
```

## License

No license has been selected yet.
