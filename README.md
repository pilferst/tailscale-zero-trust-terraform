# Tailscale Zero Trust Network (Terraform)

[![Terraform Zero Trust CI/CD](https://github.com/pilferst/tailscale-zero-trust-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/pilferst/tailscale-zero-trust-terraform/actions/workflows/terraform.yml)

Infrastructure-as-Code (IaC) configuration managing a Zero Trust Tailscale network using Terraform. This repository codifies least-privilege access control policies (`grants`), device posture enforcement, Split DNS, HA subnet routing, exit nodes, and automated policy tests.

## Architecture

```mermaid
flowchart LR
    Admin["Admin Node<br/>tag:server-admin"]
    Members["Tailnet Members<br/>autogroup:member"]
    Contractor["Contractor Node<br/>tag:contractor-default<br/>tag:contractor-brazil-capital<br/>(Linux, TS >= 1.100.0)"]
    Subnet["HA Subnet Routers<br/>server-subnet-01 / 02-site-a-prod"]
    Exit["HA Exit Nodes<br/>server-exit-node-01 / 02-site-a-prod"]
    DNS["Internal DNS (site-a-dns-1/2)<br/>10.100.100.53 / .54<br/>(site-a.internal)"]
    App["Internal Service (site-a-app)<br/>10.100.100.100:443"]
    Internet["Internet<br/>autogroup:internet"]

    Admin -- "TCP 22, 443, ICMP<br/>(tag:server-prod)" --> Subnet
    Admin -- "TCP 22, 443, ICMP<br/>(tag:server-prod)" --> Exit
    Admin -- "TCP 22, 443, ICMP" --> Contractor
    Admin -- "DNS TCP/UDP 53 (via)" --> Subnet
    Admin -- "HTTP/S, ICMP<br/>(via)" --> Exit

    Members -- "HTTP/S, ICMP<br/>(via)" --> Exit
    Exit --> Internet

    Contractor -- "DNS 53 (default) & HTTPS 443 (brazil-capital)<br/>(posture enforced, via)" --> Subnet
    Subnet --> DNS
    Subnet --> App
```

## Key Features

- **Zero Trust Access Control (`grants`):** Least-privilege policies replacing legacy ACLs — management access is restricted to `TCP 22, 443` and `ICMP`, outbound internet egress is limited to `HTTP/HTTPS/ICMP`, and internal endpoints use human-readable `hosts` aliases.
- **Layered Tagging & Device Posture Enforcement:** Contractor access is split into a baseline DNS tag (`tag:contractor-default` -> `site-a-dns-1`, `site-a-dns-2`) and a site-specific application tag (`tag:contractor-brazil-capital` -> `site-a-app:443`). Both enforce `posture:contractorLinuxMinVer` (Linux + Tailscale `>= 1.100.0`).
- **HA Routing & Auto-Approvers:** Subnet routing (`10.100.100.0/24`) and exit node egress explicitly target both primary (`01`) and secondary (`02`) site-a nodes via `via` grants and `autoApprovers` for failover readiness.
- **Automated Policy Testing:** Embedded `tests` in `policy.hujson` are validated by the Tailscale API on every plan/apply, covering admin management boundaries, TCP/UDP DNS, explicit `deny` rules, and negative posture checks (non-Linux OS and outdated client versions).
- **Split DNS & MagicDNS:** Internal domain `site-a.internal` resolved through dedicated nameservers (`10.100.100.53`, `10.100.100.54`) without overriding local DNS.
- **Destruction Safeguards:** `lifecycle { prevent_destroy = true }` protects both `tailscale_acl.main` and `tailscale_dns_configuration.main`.

## Repository Structure

| Path | Description |
| :--- | :--- |
| `providers.tf` | Terraform (`>= 1.5.0`), HCP Terraform `cloud` backend, and `tailscale/tailscale` (`~> 0.30`) provider constraints |
| `main.tf` | Manages the tailnet ACL policy (`tailscale_acl.main`) |
| `policy.hujson` | HuJSON policy defining `grants`, `postures`, `tagOwners`, `autoApprovers`, `hosts`, and `tests` |
| `dns.tf` | MagicDNS, search paths, and Split DNS configuration for `site-a.internal` |
| `devices.tf` | Device lookups, tag assignments (`tailscale_device_tags`), and subnet/exit route bindings |
| `.terraform.lock.hcl` | Provider dependency lock file for reproducible runs |
| `.github/workflows/terraform.yml` | GitHub Actions CI/CD workflow for formatting, validation, PR plans, and gated applies |
| `example/` | Reference templates for one-time onboarding auth keys (`keys.tf`, `output.tf`) and DNS import (`imports.tf`) |

## Remote State & CI/CD

- **Remote State:** Managed via **HCP Terraform** (`Local` execution mode) with encrypted remote state and state locking.
- **Pull Requests (CI):** GitHub Actions runs `hujsonfmt`, `terraform fmt -check`, `terraform validate`, and `terraform plan`, posting the plan summary directly as a PR comment.
- **Production Deployments (CD):** Merging to `main` triggers `terraform apply`, gated by a protected `production` GitHub Environment with mandatory manual approval.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5.0`
- An **HCP Terraform** organization and workspace configured in `providers.tf` (update the `cloud` block if forking this repository)
- A Tailscale account with an OAuth client configured with the required scopes (`policy_file`, `dns`, `devices:core`, `devices:routes`; `auth_keys` is optional and only needed for `example/keys.tf`)
- *(Optional)* [`hujsonfmt`](https://github.com/tailscale/hujson) for formatting `policy.hujson`

## Usage

Standard production changes follow a GitOps workflow: open a Pull Request to trigger an automated `terraform plan`, merge to `main`, and approve the `production` deployment in GitHub Actions.

For local validation or troubleshooting:

1. **Authenticate with HCP Terraform:**

   ```bash
   terraform login
   ```

2. **Export Tailscale OAuth credentials:**

   ```bash
   export TAILSCALE_OAUTH_CLIENT_ID="your-client-id"
   export TAILSCALE_OAUTH_CLIENT_SECRET="your-client-secret"
   ```

3. **Initialize and preview changes:**

   ```bash
   terraform init
   terraform plan
   ```

## Onboarding New Nodes (Reference)

Templates for generating single-use, preauthorized onboarding keys (1-hour TTL) are stored in `example/keys.tf` and `example/output.tf`. Copy them into the root directory only during node provisioning, retrieve the sensitive key via `terraform output`, and remove the temporary key resources from state after registration.

## Formatting & Validation

```bash
terraform fmt -recursive
terraform validate
hujsonfmt -w policy.hujson
```