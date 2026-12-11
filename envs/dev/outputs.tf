output "app_url" {
  value = module.container_app.app_url
}

output "log_analytics_workspace_id" {
  value = module.container_app.log_analytics_workspace_id
}

output "probe_job_name" {
  value = module.container_app.probe_job_name
}

output "key_vault_private_ip" {
  value = module.key_vault.private_endpoint_ip
}
