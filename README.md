# Tailscale Zero Trust Network (Terraform)
[![Terraform Zero Trust CI/CD](https://github.com/pilferst/tailscale-zero-trust-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/pilferst/tailscale-zero-trust-terraform/actions/workflows/terraform.yml)

Infrastructure-as-Code (IaC) configuration managing a Zero Trust Tailscale network using Terraform. This repository codifies access control policies (`grants`), device posture enforcement, Split DNS, subnet routing, exit nodes, and automated policy tests.

## Architecture

```mermaid
flowchart LR
    Admin["Admin Node<br/>tag:server-admin"]
    Contractor["Contractor Node<br/>tag:contractor-default<br/>(Linux, TS >= 1.100.0)"]
    Subnet["Subnet Router<br/>server-subnet-01-site-a-prod"]
    Exit["Exit Node<br/>server-exit-node-01-site-a-prod"]
    DNS["Internal DNS<br/>10.100.100.53 / .54<br/>(site-a.internal)"]
    App["Internal Service<br/>10.100.100.100:443"]
    Internet["Internet<br/>autogroup:internet"]

    Admin -- "Full access (tag:server-prod)" --> Subnet
    Admin -- "Full access (tag:server-prod)" --> Exit
    Admin -- "Full access" --> Contractor
    Admin -- "DNS (TCP/UDP 53)" --> Subnet
    Admin -- "Egress (via)" --> Exit --> Internet

    Contractor -- "HTTPS 443 & DNS 53<br/>(posture enforced)" --> Subnet
    Subnet --> DNS
    Subnet --> App
```

## Key Features

- **Zero Trust Access Control (`grants`):** Least-privilege policies replacing legacy ACLs, with traffic explicitly routed `via` designated subnet routers and exit nodes.
- **Device Posture Enforcement:** Contractor nodes (`tag:contractor-default`) must run Linux with Tailscale `>= 1.100.0` (`posture:contractorLinuxMinVer`) to reach internal HTTPS (`10.100.100.100:443`) and DNS services.
- **Automated Policy Testing:** Embedded `tests` in `policy.hujson` validated by the Tailscale API on every apply, covering admin SSH, compliant contractor access, and explicit `deny` rules.
- **Split DNS & MagicDNS:** Internal domain `site-a.internal` resolved through dedicated nameservers (`10.100.100.53`, `10.100.100.54`) without overriding local DNS.
- **Auto-Approvers & HA Readiness:** Pre-approved route (`10.100.100.0/24`) and exit node tags prepared for primary and secondary site-a nodes.
- **Tailscale SSH:** Check-mode SSH enabled for `autogroup:member` accessing their own devices (`autogroup:self`).
- **Destruction Safeguards:** `lifecycle { prevent_destroy = true }` protects both `tailscale_acl.main` and `tailscale_dns_configuration.main`.

## Repository Structure

| Path | Description |
| :--- | :--- |
| `providers.tf` | Terraform (`>= 1.5.0`), HCP Terraform `cloud` backend, and `tailscale/tailscale` (`~> 0.30`) provider constraints |
| `main.tf` | Manages the tailnet ACL policy (`tailscale_acl.main`) |
| `policy.hujson` | HuJSON policy defining `grants`, `postures`, `ssh`, `tagOwners`, `autoApprovers`, and `tests` |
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