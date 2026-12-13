# Lab 4 - Azure Policy for the subscription of the status page (Lab 3).
#
# DOCUMENTATION ONLY: this file is NOT applied by the pipeline. The pipeline identity
# probably has only the Contributor role, and Contributor cannot create policy
# assignments (that needs Owner or "Resource Policy Contributor"). The policies were
# assigned by hand in the Azure portal (see README.md, block 2). This file shows the same
# assignment as code, so that it is reproducible and reviewable.
#
# Every policy starts with the effect "Audit": it only REPORTS non-compliant resources.
# "Deny" would block the deployment of the status page (the static website needs public
# blob access and the Function uses the storage key), so Deny comes later, after the fixes.
#
# The built-in definitions are looked up by display name, so no GUID is typed by hand.

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

variable "subscription_id" {
  type        = string
  description = "Subscription that contains the status page (Azure for Students, group 6)."
}

locals {
  scope = "/subscriptions/${var.subscription_id}"

  # display name of the built-in policy => short assignment name
  audit_policies = {
    "Secure transfer to storage accounts should be enabled"            = "g6-storage-https-only"
    "Storage accounts should have the specified minimum TLS version"   = "g6-storage-min-tls"
    "Storage accounts should prevent shared key access"                = "g6-storage-no-shared-key"
    "Storage account public access should be disallowed"               = "g6-storage-no-public-access"
    "Function apps should only be accessible over HTTPS"               = "g6-function-https-only"
  }
}

data "azurerm_policy_definition" "builtin" {
  for_each     = local.audit_policies
  display_name = each.key
}

resource "azurerm_subscription_policy_assignment" "audit" {
  for_each             = local.audit_policies
  name                 = each.value
  display_name         = "Group 6 - ${each.key}"
  subscription_id      = local.scope
  policy_definition_id = data.azurerm_policy_definition.builtin[each.key].id

  # All five definitions have an "effect" parameter. Only the min-TLS one needs a 2nd value.
  # If one definition does not accept "Audit" in your tenant, pick the non-deny option in the portal.
  parameters = jsonencode({
    for k, v in {
      effect            = { value = "Audit" }
      minimumTlsVersion = { value = "TLS1_2" }
    } : k => v if k == "effect" || each.value == "g6-storage-min-tls"
  })
}
