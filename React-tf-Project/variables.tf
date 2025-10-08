variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "West Europe"
}

variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "Path to the SSH public key used to access the VM"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "ssh_private_key" {
  description = "Path to the SSH private key used by provisioners to connect"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "address_space" {
  description = "CIDR for the virtual network"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_prefix" {
  description = "CIDR for the subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "react_repo_url" {
  description = "Git repository URL of the React app"
  type        = string
  default     = "https://github.com/eyolegoo/my-react-app.git"
}

variable "tags_base" {
  description = "Base tags applied to all resources"
  type        = map(string)
  default     = {
    project = "react-app"
    owner   = "Godwin Williams"
  }
}

variable "env_settings" {
  description = "Per-environment settings"
  type = map(object({
    rg_suffix        : string
    location         : string
    vm_size          : string
    address_space    : string
    subnet_prefix    : string
    extra_tags       : map(string)
  }))
  default = {
    dev = {
      rg_suffix     = "dev"
      location      = "West Europe"
      vm_size       = "Standard_B1s"
      address_space = "10.10.0.0/16"
      subnet_prefix = "10.10.1.0/24"
      extra_tags    = { environment = "dev" }
    }
    prod = {
      rg_suffix     = "prod"
      location      = "West Europe"
      vm_size       = "Standard_B1s"
      address_space = "10.20.0.0/16"
      subnet_prefix = "10.20.1.0/24"
      extra_tags    = { environment = "prod" }
    }
  }
}