locals {
  tags = {
    course = "cloud-computing"
    team   = var.project
    lab    = "lab3"
  }

  func_name = "func-${var.project}-lab3-${random_string.suffix.result}"

  # The function calls these URLs every minute and writes the result to status.json.
  # Demo-Target is a page we can delete on purpose to see the status turn red.
  check_targets = [
    { name = "Status-Page", url = azurerm_storage_account.app.primary_web_endpoint },
    { name = "Demo-Target", url = "${azurerm_storage_account.app.primary_web_endpoint}demo.html" },
    { name = "FH-Website", url = "https://www.technikum-wien.at" },
  ]
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

resource "azurerm_resource_group" "lab3" {
  name     = "rg-${var.project}-lab3"
  location = var.location
  tags     = local.tags
}

# One storage account for three jobs: static website (status page),
# function runtime storage and the deployment package of the function.
resource "azurerm_storage_account" "app" {
  name                            = "st${var.project}lab3${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.lab3.name
  location                        = azurerm_resource_group.lab3.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = true
  tags                            = local.tags

  static_website {
    index_document     = "index.html"
    error_404_document = "index.html"
  }
}

resource "azurerm_storage_container" "deploy" {
  name                  = "function-deploy"
  storage_account_id    = azurerm_storage_account.app.id
  container_access_type = "private"
}

# The files of the status page go into the special container $web.
resource "azurerm_storage_blob" "index" {
  name                   = "index.html"
  storage_account_name   = azurerm_storage_account.app.name
  storage_container_name = "$web"
  type                   = "Block"
  source                 = "${path.module}/website/index.html"
  content_type           = "text/html"
  content_md5            = filemd5("${path.module}/website/index.html")
}

resource "azurerm_storage_blob" "demo" {
  name                   = "demo.html"
  storage_account_name   = azurerm_storage_account.app.name
  storage_container_name = "$web"
  type                   = "Block"
  source                 = "${path.module}/website/demo.html"
  content_type           = "text/html"
  content_md5            = filemd5("${path.module}/website/demo.html")
}

resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${var.project}-lab3"
  location            = azurerm_resource_group.lab3.location
  resource_group_name = azurerm_resource_group.lab3.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.tags
}

resource "azurerm_application_insights" "main" {
  name                = "appi-${var.project}-lab3"
  location            = azurerm_resource_group.lab3.location
  resource_group_name = azurerm_resource_group.lab3.name
  workspace_id        = azurerm_log_analytics_workspace.main.id
  application_type    = "web"
  tags                = local.tags
}

resource "azurerm_service_plan" "func" {
  name                = "plan-${var.project}-lab3"
  location            = azurerm_resource_group.lab3.location
  resource_group_name = azurerm_resource_group.lab3.name
  os_type             = "Linux"
  sku_name            = "FC1"
  tags                = local.tags
}

# Azure Functions, Flex Consumption plan. The code itself is deployed by the
# pipeline (folder lab/lab3/function), Terraform only creates the app.
resource "azurerm_function_app_flex_consumption" "checker" {
  name                = local.func_name
  resource_group_name = azurerm_resource_group.lab3.name
  location            = azurerm_resource_group.lab3.location
  service_plan_id     = azurerm_service_plan.func.id

  storage_container_type      = "blobContainer"
  storage_container_endpoint  = "${azurerm_storage_account.app.primary_blob_endpoint}${azurerm_storage_container.deploy.name}"
  storage_authentication_type = "StorageAccountConnectionString"
  storage_access_key          = azurerm_storage_account.app.primary_access_key

  runtime_name           = "python"
  runtime_version        = "3.11"
  maximum_instance_count = 40
  instance_memory_in_mb  = 2048

  site_config {
    application_insights_connection_string = azurerm_application_insights.main.connection_string
  }

  app_settings = {
    AzureWebJobsStorage = azurerm_storage_account.app.primary_connection_string
    CHECK_TARGETS       = jsonencode(local.check_targets)
  }

  tags = local.tags
}
