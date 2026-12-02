terraform {
  required_version = ">= 1.9, < 2.0"

  # Remote state in Azure Storage. The values live in backend.hcl and are
  # passed with: terraform init -backend-config=backend.hcl
  backend "azurerm" {}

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
}

# The subscription ID is not hard-coded: it comes from the environment
# variable ARM_SUBSCRIPTION_ID (set by the pipeline, exported locally).
provider "azurerm" {
  features {}
}
