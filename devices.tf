data "tailscale_device" "server-subnet-01-site-a-prod" {
  hostname = "server-subnet-01-site-a-prod"
}

data "tailscale_device" "server-exit-node-01-site-a-prod" {
  hostname = "server-exit-node-01-site-a-prod"
}

data "tailscale_device" "server-admin-node-site-a-prod" {
  hostname = "server-admin-node-site-a-prod"
}

resource "tailscale_device_tags" "server-subnet-01-site-a-prod" {
  device_id  = data.tailscale_device.server-subnet-01-site-a-prod.node_id
  tags       = ["tag:server-subnet-01-site-a-prod", "tag:server-prod", "tag:server-site-a-prod"]
  depends_on = [tailscale_acl.main]
}

resource "tailscale_device_subnet_routes" "server-subnet-01-site-a-prod" {
  device_id = data.tailscale_device.server-subnet-01-site-a-prod.node_id
  routes = [
    "10.100.100.0/24",
  ]
}

resource "tailscale_device_tags" "server-exit-node-01-site-a-prod" {
  device_id  = data.tailscale_device.server-exit-node-01-site-a-prod.node_id
  tags       = ["tag:server-exit-node-01-site-a-prod", "tag:server-prod", "tag:server-site-a-prod"]
  depends_on = [tailscale_acl.main]
}

resource "tailscale_device_subnet_routes" "server-exit-node-01-site-a-prod" {
  device_id = data.tailscale_device.server-exit-node-01-site-a-prod.node_id
  routes = [
    "0.0.0.0/0",
    "::/0",
  ]
}

resource "tailscale_device_tags" "server-admin-node-site-a-prod" {
  device_id  = data.tailscale_device.server-admin-node-site-a-prod.node_id
  tags       = ["tag:server-admin"]
  depends_on = [tailscale_acl.main]
}