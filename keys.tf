/*
resource "tailscale_tailnet_key" "admin_server" {
  reusable      = false
  ephemeral     = false
  preauthorized = true
  expiry        = 3600 # Срок жизни неиспользованного ключа в секундах (1 час)
  description   = "One-time onboarding key for admin server"

  tags = [
    "tag:server-admin",
  ]

  # Гарантируем, что теги сначала зарегистрируются в policy.hujson
  depends_on = [tailscale_acl.main]
}
*/

/*
resource "tailscale_tailnet_key" "server-contractor-brazil-capital-01-ext" {
  reusable      = false
  ephemeral     = false
  preauthorized = true
  expiry        = 3600 # Срок жизни неиспользованного ключа в секундах (1 час)
  description   = "One-time onboarding key for admin server"

  tags = [
    "tag:contractor-default",
    "tag:contractor-brazil-capital",
  ]

  # Гарантируем, что теги сначала зарегистрируются в policy.hujson
  depends_on = [tailscale_acl.main]
}

*/