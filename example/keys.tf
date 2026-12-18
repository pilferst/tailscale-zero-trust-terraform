# Reference template: copy to the root directory when onboarding a new node
resource "tailscale_tailnet_key" "admin_server" {
  reusable      = false
  ephemeral     = false
  preauthorized = true
  expiry        = 3600 # lifetime 1 hour
  description   = "One-time onboarding key for admin server"

  tags = [
    "tag:server-admin",
  ]

  # Check tags
  depends_on = [tailscale_acl.main]
}



resource "tailscale_tailnet_key" "server-contractor-brazil-capital-01-ext" {
  reusable      = false
  ephemeral     = false
  preauthorized = true
  expiry        = 3600
  description   = "One-time onboarding key for contractor server"

  tags = [
    "tag:contractor-default",
    "tag:contractor-brazil-capital",
  ]

  # Check tags
  depends_on = [tailscale_acl.main]
}
