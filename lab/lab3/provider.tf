terraform {
  required_version = ">= 1.9, < 2.0"

  # Remote state in Azure Storage. The values are passed by the pipeline
  # (or locally with: terraform init -backend-config=backend.hcl)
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

# The subscription ID comes from ARM_SUBSCRIPTION_ID (set by the pipeline).
# The extra providers are registered once, so the first apply does not fail
# with "resource provider not registered".
provider "azurerm" {
  features {
    # Application Insights creates a hidden alert rule; without this, destroy fails on the resource group.
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }

  resource_providers_to_register = [
    "Microsoft.Web",
    "Microsoft.App", # Flex Consumption runs on this resource provider
    "Microsoft.OperationalInsights",
    "Microsoft.Insights",
    "Microsoft.AlertsManagement",
  ]
}
