# Reference template: one-time import used to bring existing Tailscale DNS settings under Terraform management
import {
  to = tailscale_dns_configuration.main
  id = "dns_configuration"
}