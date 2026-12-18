# Reference template: copy to the root directory when onboarding a new node
output "admin_server_auth_key" {
  description = "One-time auth key for registering the admin server"
  value       = tailscale_tailnet_key.admin_server.key
  sensitive   = true
}



output "server-contractor-brazil-capital-01-ext_auth_key" {
  description = "One-time auth key for registering the contractor server"
  value       = tailscale_tailnet_key.server-contractor-brazil-capital-01-ext.key
  sensitive   = true
}

