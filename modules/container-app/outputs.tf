output "app_url" {
  value = "https://${azurerm_container_app.this.ingress[0].fqdn}"
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.this.workspace_id
}

output "probe_job_name" {
  value = try(azurerm_container_app_job.probe[0].name, null)
}
