# Secure Azure Linux VM with Terraform

This project creates an Azure resource group and deploys an Ubuntu 22.04 LTS VM
and its network resources into it. Authentication is passwordless:

- Local operators use their short-lived Azure CLI session.
- GitHub Actions uses Azure workload identity federation (OIDC).
- Terraform state uses Azure AD authorization, not storage account keys.
- The VM accepts SSH keys only, with port 22 limited to one configured CIDR.

The VNet and subnet use `10.0.0.0/29`, the smallest Azure IPv4 subnet size.
It contains eight addresses; Azure reserves five, leaving three usable addresses
for the VM NIC and limited future platform use.

## Security model

Never put an Azure client secret, password, access key, or private SSH key in
this repository or in `terraform.tfvars`. The Azure subscription ID, tenant ID,
client ID, resource-group name, and SSH **public** key are identifiers rather
than secrets and can be stored as GitHub environment variables.

An Azure administrator should create the state storage separately. Because this
configuration creates the deployment resource group, grant the identity only:

- A custom subscription-scope role that permits resource-group creation and
  management of the resource types in this configuration; if that is not
  available, `Contributor` at subscription scope
- `Storage Blob Data Contributor` on the Terraform state container

Do not grant `Owner`; role-assignment creation is not required by this project.

## One-time Azure setup

Create a separate state resource group, storage account, and private state
container. Enable storage-account firewall
or private-endpoint controls appropriate for the runner network, soft delete,
versioning, and resource locks where your recovery policy requires them.

For GitHub Actions, create an Entra application or user-assigned managed
identity with a federated credential whose subject exactly matches the protected
GitHub environment:

```text
repo:<github-owner>/<github-repository>:environment:azure-production
```

Use audience `api://AzureADTokenExchange`. Configure required reviewers and
restrict deployment branches on the `azure-production` GitHub environment.

## Local deployment

Sign in interactively and select the subscription. Terraform automatically uses
the Azure CLI session; no credentials are written into Terraform files.

```bash
az login
az account set --subscription "<subscription-id>"
export ARM_SUBSCRIPTION_ID="<subscription-id>"

cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars
# Edit both local files. Set allowed_ssh_cidr to your public IP with /32.

terraform init -backend-config=backend.hcl
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Both local configuration files and plan/state files are ignored by Git.

## GitHub Actions deployment

The workflow is manual and uses the protected `azure-production` environment.
Add these environment variables in GitHub:

- `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`
- `AZURE_RESOURCE_GROUP_NAME`, `ALLOWED_SSH_CIDR`, `SSH_PUBLIC_KEY`
- `TFSTATE_RESOURCE_GROUP`, `TFSTATE_STORAGE_ACCOUNT`, `TFSTATE_CONTAINER`

Run the workflow with `plan` first. Select `apply` only after reviewing the plan.
The workflow's `id-token: write` permission only permits requesting an OIDC
token; Azure still validates the exact federated credential and RBAC roles.

## Remove the VM resources

```bash
terraform destroy
```

State storage is not destroyed by this configuration. The VM resource group and
everything Terraform created inside it are destroyed.

## License

No license has been selected yet.
