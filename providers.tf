terraform {
  required_version = ">= 1.5.0"

  cloud {
    organization = "tailscale-zero-trust"

    workspaces {
      name = "tailscale-zero-trust"
    }
  }


  required_providers {
    tailscale = {
      source  = "tailscale/tailscale"
      version = "~> 0.30"
    }
  }
}

# Auth is configured via TAILSCALE_OAUTH_CLIENT_ID and TAILSCALE_OAUTH_CLIENT_SECRET env vars
provider "tailscale" {}