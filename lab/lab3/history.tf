# Extension "history": a saved query in Log Analytics that shows every check
# of the status function (the function writes lines like
# "CHECK name=Status-Page status=UP code=200 ms=120").
resource "azurerm_log_analytics_saved_search" "check_history" {
  name                       = "StatusCheckHistory"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  category                   = "Group6"
  display_name               = "Status check history (last 24 hours)"

  query = <<-KQL
    AppTraces
    | where TimeGenerated > ago(24h) and Message startswith "CHECK"
    | parse Message with "CHECK name=" Name " status=" Status " code=" Code " ms=" Ms
    | project TimeGenerated, Name, Status, Code, Ms
    | order by TimeGenerated desc
  KQL
}

output "history_saved_search" {
  description = "Where to find the history in the portal"
  value       = "Log Analytics workspace ${azurerm_log_analytics_workspace.main.name} > Logs > Queries > Saved queries > ${azurerm_log_analytics_saved_search.check_history.display_name}"
}
