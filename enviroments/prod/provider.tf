terraform {
  required_version = "~> 1.9"

  backend "azurerm" {
    resource_group_name  = "rg-devops"
    storage_account_name = "storageshailendra"
    container_name       = "prod-container"
    key                  = "prod.terraform.tfstate"
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}
