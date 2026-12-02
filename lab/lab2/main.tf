resource "random_string" "suffix" {
  length  = 5
  lower   = true
  numeric = true
  upper   = false
  special = false
}

resource "azurerm_resource_group" "lab2" {
  name     = "rg-${var.project}-lab2"
  location = var.location

  tags = {
    course = "clco"
    team   = var.project
    lab    = "lab2"
  }
}

# Storage account names are globally unique, 3-24 lowercase letters and numbers.
resource "azurerm_storage_account" "lab2" {
  name                = "st${var.project}lab2${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.lab2.name
  location            = azurerm_resource_group.lab2.location

  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  allow_nested_items_to_be_public = false

  tags = azurerm_resource_group.lab2.tags
}

resource "azurerm_storage_container" "demo" {
  name                  = "demo"
  storage_account_id    = azurerm_storage_account.lab2.id
  container_access_type = "private"
}
