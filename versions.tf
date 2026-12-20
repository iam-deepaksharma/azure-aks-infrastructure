terraform {
  required_version = ">= 1.8.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Backend is configured at init time:
  # terraform init -backend-config=backend/dev.hcl
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}
