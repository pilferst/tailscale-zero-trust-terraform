# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform from "dns_configuration"
resource "tailscale_dns_configuration" "main" {
  magic_dns          = true
  override_local_dns = false
  search_paths       = ["site-a.internal"]

  split_dns {
    domain = "site-a.internal"
    nameservers {
      address = "10.100.100.53"
    }
    nameservers {
      address = "10.100.100.54"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

