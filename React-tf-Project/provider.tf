provider "azurerm" {
  features {}
  # Use Azure CLI or Service Principal auth when applying.
  # Set resource_provider_registrations = "none" if your principal cannot register providers.
}