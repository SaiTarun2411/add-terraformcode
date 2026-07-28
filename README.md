# Secure Azure Linux VM with Terraform

This project creates an Azure resource group and deploys an Ubuntu 22.04 LTS VM
and its network resources into it. Authentication is passwordless:

- Local operators use their short-lived Azure CLI session.
- Terraform state is stored locally in `terraform.tfstate`.
- The VM accepts SSH keys only, with port 22 limited to one configured CIDR.

The VNet and subnet use `10.73.42.0/29`, the smallest Azure IPv4 subnet size.
It contains eight addresses; Azure reserves five, leaving three usable addresses
for the VM NIC and limited future platform use.

The subscription policy allows deployments in Italy North, Poland Central,
Spain Central, Sweden Central, and Switzerland North. The configuration uses
`italynorth`, where the configured Ubuntu 22.04 image and `Standard_B2ats_v2`
SKU are both listed. This newer AMD burstable VM has two vCPUs and 1 GiB RAM;
the subscription has 10 approved Basv2-family cores in this region. Legacy
B1 SKUs returned live capacity restrictions in several allowed regions.
The existing resource group's metadata location remains `uksouth`; Azure permits
resources inside a resource group to use a different region.

## Security model

Never put an Azure client secret, password, access key, or private SSH key in
this repository or in `terraform.tfvars`. The Azure subscription ID, tenant ID,
client ID, resource-group name, and SSH **public** key are identifiers rather
than secrets and can be stored as GitHub environment variables.

Because this configuration creates the deployment resource group, grant the
deployment identity only:

- A custom subscription-scope role that permits resource-group creation and
  management of the resource types in this configuration; if that is not
  available, `Contributor` at subscription scope

Do not grant `Owner`; role-assignment creation is not required by this project.

## Local deployment

Sign in interactively and select the subscription. Terraform automatically uses
the Azure CLI session; no credentials are written into Terraform files.

```bash
az login
az account set --subscription "<subscription-id>"
export ARM_SUBSCRIPTION_ID="<subscription-id>"

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars. Set allowed_ssh_cidr to your public IP with /32.

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Terraform creates `terraform.tfstate` in this directory. State and plan files
are ignored by Git. They can contain sensitive infrastructure data, so protect
and back them up securely. Losing the state file breaks Terraform's ability to
manage the deployed resources.

## GitHub Actions

The workflow only runs formatting and validation checks. It intentionally does
not run `plan` or `apply`, because a hosted runner would lose the local state
when the job ends.

## Remove the VM resources

```bash
terraform destroy
```

The VM resource group and everything Terraform created inside it are destroyed.

## License

No license has been selected yet.
