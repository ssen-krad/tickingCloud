# Terraform Settings Block

terraform {
  required_version = "1.11.4"

  # Map providers to their sources
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.1.0"
    }

    azuread = {
      source  = "hashicorp/azuread"
      version = "3.3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "" # Add Azure Subscription ID
}
