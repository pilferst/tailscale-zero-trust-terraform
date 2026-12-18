resource "tailscale_acl" "main" {
  acl = file("${path.module}/policy.hujson")


  lifecycle {
    prevent_destroy = true
  }
}