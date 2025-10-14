terraform {
  required_version = ">= 1.4.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      # pin to a stable major; update as you validate in your environment
      version = "~> 3.0"
    }
  }

  # If you want to configure a remote backend here, add your backend config.
  # Example (commented):
  # backend "azurerm" {
  #   resource_group_name  = "tfstate-rg"
  #   storage_account_name = "mystorageacct"
  #   container_name       = "tfstate"
  #   key                  = "${terraform.workspace}.terraform.tfstate"
  # }
}

provider "azurerm" {
  features {}
}
