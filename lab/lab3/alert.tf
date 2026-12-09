# Extension "alert": sends an e-mail when the status function logs a DOWN.
# The address is NOT in the code: the pipeline reads it from the repository
# variable ALERT_EMAIL (Settings > Secrets and variables > Actions > Variables).
variable "alert_email" {
  description = "E-mail address that receives the alert"
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+$", var.alert_email))
    error_message = "alert_email must be set (repository variable ALERT_EMAIL)."
  }
}

resource "azurerm_monitor_action_group" "mail" {
  name                = "ag-${var.project}-lab3"
  resource_group_name = azurerm_resource_group.lab3.name
  short_name          = "g6alert"
  tags                = local.tags

  email_receiver {
    name                    = "team"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

# skip_query_validation: the table AppTraces only exists after the first log line arrived.
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "site_down" {
  name                  = "alert-site-down"
  resource_group_name   = azurerm_resource_group.lab3.name
  location              = azurerm_resource_group.lab3.location
  description           = "At least one checked service reported DOWN"
  severity              = 2
  evaluation_frequency  = "PT5M"
  window_duration       = "PT5M"
  scopes                = [azurerm_log_analytics_workspace.main.id]
  skip_query_validation = true
  tags                  = local.tags

  criteria {
    query = <<-KQL
      AppTraces
      | where Message startswith "CHECK" and Message contains "status=DOWN"
    KQL

    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0

    failing_periods {
      minimum_failing_periods_in_evaluated_periods = 1
      number_of_evaluation_periods                 = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.mail.id]
  }
}

