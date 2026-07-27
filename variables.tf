variable "location" {
  description = "Azure region in which to create the resources."
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "Name of the existing resource group. Keeping resource-group creation outside this configuration permits resource-group-scoped least-privilege access."
  type        = string
  default     = "rg-terraform-vm"
}

variable "vm_name" {
  description = "Name of the virtual machine."
  type        = string
  default     = "vm-terraform-linux"
}

variable "vm_size" {
  description = "Azure VM SKU."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Administrator username for SSH access."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to the local SSH public key."
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "allowed_ssh_cidr" {
  description = "Source CIDR allowed to connect over SSH. Set this to your public IP as x.x.x.x/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "allowed_ssh_cidr must be a valid IPv4 or IPv6 CIDR block."
  }
}

variable "tags" {
  description = "Tags applied to all supported resources."
  type        = map(string)
  default = {
    environment = "dev"
    managed_by  = "terraform"
  }
}
