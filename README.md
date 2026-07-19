# 💙 Cisco ACI **Cloud Application Container** Terraform Module

> Manage a Cisco ACI **cloud application container** — the cloud-policy grouping construct (class `cloudApp`, DN `uni/tn-{name}/cloudapp-{name}`) under a tenant on a Cisco Cloud APIC (Cloud Network Controller) that cloud EPGs compose under — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI cloud application container and its metadata tail as one coherent, secure-by-default unit:

- ☁️ **The cloud application container** (`aci_cloud_applicationcontainer.this`) — the cloud-policy grouping construct on a Cisco Cloud APIC (Cloud Network Controller), addressed by the Distinguished Name `uni/tn-{tenant}/cloudapp-{name}`.
- 🏷️ **The ACI metadata tail this resource exposes** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed objects are identifiable in APIC), `name_alias`, and `description`. This keystone's live schema has no `annotations`/`tags` lists and no typed `relation_to_*` relations.
- 🔑 **Scope, not credentials** — the container's only required scope is its parent tenant's DN; authentication and the APIC URL are the caller's provider concern and are never module variables.
- 🌐 **Cloud-only construct** — this resource applies to a Cisco Cloud APIC (Cloud Network Controller) tenant, not an on-premises fabric.

> 💡 **Why it matters:** the cloud application container is the anchor cloud EPGs nest under in a Cloud Network Controller tenant — the cloud analog of an on-premises application profile. A consistent, identifiable container is the foundation the cloud-EPG module wires into through its parent DN input.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco Cloud APIC / Cloud Network Controller (provider auth, out of band)"]:::ext
  tenant["terraform-aci-tenant"]:::sib
  cac["terraform-aci-cloud-application-container (this module)"]:::this
  ca["aci_cloud_applicationcontainer - class cloudApp - DN uni/tn-{name}/cloudapp-{name}"]:::keystone
  cepg["terraform-aci-cloud-epg"]:::sib

  apic -->|"provider configured by caller"| cac
  tenant -->|"tenant_dn"| cac
  cac -->|"manages"| ca
  cac -->|"cloud application container DN"| cepg

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The cloud application container sits directly under the tenant in the cloud-policy tree. It takes the
tenant's DN as its only required parent input and emits an `id` (its own DN,
`uni/tn-{name}/cloudapp-{name}`) that a cloud EPG module consumes as its parent DN.

## 🧬 What this module builds

```mermaid
graph TD
  n["cloud_application_container.name (required, immutable)"]:::in
  p["tenant_dn (required parent)"]:::in
  meta["annotation / name_alias / description"]:::in
  this["aci_cloud_applicationcontainer.this (keystone, cloudApp)"]:::this
  oid["output: id (DN uni/tn-{name}/cloudapp-{name})"]:::out
  onm["output: name"]:::out

  p --> this
  n --> this
  meta --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_cloud_applicationcontainer` | `this` | 1 (keystone) | The cloud application container / cloud-policy grouping construct (`cloudApp`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | Parent tenant DN only (`tenant_dn`) — no other scope inputs. |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`cloud_application_container.name` is immutable.** Changing it forces replacement — a brand-new container, and any cloud EPGs created under its DN go with it. Treat renames as migrations.
- ⚠️ **This resource has not migrated to the plugin-framework shape.** It is a classic (SDKv2) resource, and its live schema exposes the parent only through **`tenant_dn`** — there is no `parent_dn` alternative to prefer here, unlike migrated siblings in this suite (e.g. the bridge domain) that deprecate `tenant_dn` in favor of `parent_dn`. This module uses `tenant_dn` because it is the only attribute the live schema provides.
- ℹ️ **No `annotations` / `tags` lists, no `relation_to_*` relations.** The live schema for this keystone exposes only `annotation` (singular), `name_alias`, and `description` beyond `name` and `tenant_dn` — this module models exactly that and nothing more.
- ℹ️ **`id` is the DN** (`uni/tn-{name}/cloudapp-{name}`), computed by APIC at create. It is the value a cloud-EPG module consumes as its parent DN.
- 🌐 **Cloud Network Controller only.** `aci_cloud_applicationcontainer` targets a Cisco Cloud APIC (Cloud Network Controller) tenant; it has no equivalent on an on-premises (classic) APIC fabric.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / delete a cloud application container:** the `tenant-admin` role (or a custom role with
  cloud-tenant-admin **write** privilege) scoped to the tenant's security domain on the Cloud Network
  Controller.
- **No additional read privileges are required** — this keystone carries no relationships to objects outside
  its own tenant.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g.
`ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable **Cisco Cloud APIC (Cloud Network Controller)** (`ACI_URL`) whose version is compatible with
  the `~> 2.20` provider, with the provider configured and authenticated by the caller. This resource is not
  supported against an on-premises APIC fabric.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the
  provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- The parent tenant must exist (e.g. via `terraform-aci-tenant`, or a tenant already onboarded to the Cloud
  Network Controller) so the provider's DN validation of `tenant_dn` passes.

## 📁 Module Structure

```
terraform-aci-cloud-application-container/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # tenant_dn + the cloud application container object — typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_cloud_applicationcontainer.this (keystone) + metadata tail
├── outputs.tf       # id (the DN) first, then name
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = "uni/tn-cloud-prod"

  cloud_application_container = {
    name = "web-tier"
  }
}

output "cloud_app_container_dn" {
  value = module.cloud_app_container.id # pass this as the parent DN to a cloud-epg module
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `tenant_dn` | `string` (DN) | `terraform-aci-tenant` (or an existing Cloud Network Controller tenant) |
| `cloud_application_container` | `object({...})` | caller (name + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Cloud application container DN (`uni/tn-{name}/cloudapp-{name}`) — primary reference | `terraform-aci-cloud-epg` (as the parent DN for cloud EPGs created here) |
| `name` | Cloud application container name | composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — a cloud application container with secure defaults</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = module.tenant.id

  cloud_application_container = {
    name = "web-tier"
  }
}
```

> 💡 The minimal call creates only the container. `annotation` is preserved as `orchestrator:terraform`, so the object is identifiable as Terraform-managed in APIC, and no permissive posture is introduced.
</details>

<details><summary><strong>2 · Description and GUI alias</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = module.tenant.id

  cloud_application_container = {
    name        = "web-tier"
    name_alias  = "Web Tier"
    description = "Cloud application container for the web tier — owned by the cloud platform team"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded in the DN.
</details>

<details><summary><strong>3 · A custom annotation marker</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = module.tenant.id

  cloud_application_container = {
    name       = "web-tier"
    annotation = "orchestrator:terraform:cloud-platform-team"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that marker.
</details>

<details><summary><strong>4 · Naming rule violation (rejected at plan time)</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = module.tenant.id

  cloud_application_container = {
    name = "web tier!" # contains a space and "!" — rejected
  }
}
```

> ⚠️ `cloud_application_container.name` must match `^[a-zA-Z0-9_.:-]+$` and be 1-64 characters; this call fails plan-time validation rather than reaching APIC with an invalid name.
</details>

<details><summary><strong>5 · Multiple cloud application containers per tenant</strong></summary>

```hcl
module "web_tier" {
  source                       = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn                    = module.tenant.id
  cloud_application_container  = { name = "web-tier" }
}

module "app_tier" {
  source                       = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn                    = module.tenant.id
  cloud_application_container  = { name = "app-tier" }
}
```

> 💡 A tenant commonly hosts several cloud application containers, one per application tier or workload boundary. Each is an independent instance of this module.
</details>

<details><summary><strong>6 · Many containers from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  cloud_app_containers = {
    "web-tier" = { name = "web-tier", description = "Public-facing web tier" }
    "app-tier" = { name = "app-tier", description = "Internal application tier" }
    "data-tier" = { name = "data-tier", description = "Data tier" }
  }
}

module "cloud_app_containers" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  for_each = local.cloud_app_containers

  tenant_dn                   = module.tenant.id
  cloud_application_container = each.value
}

output "cloud_app_container_dns" {
  value = { for k, m in module.cloud_app_containers : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a fleet of cloud application containers from a single, auditable map.
</details>

<details><summary><strong>7 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn                   = module.tenant.id
  cloud_application_container = { name = "web-tier" }
}

output "cloud_app_container_dn"   { value = module.cloud_app_container.id }   # uni/tn-cloud-prod/cloudapp-web-tier
output "cloud_app_container_name" { value = module.cloud_app_container.name }
```

</details>

<details><summary><strong>8 · Wiring the tenant DN into this module</strong></summary>

```hcl
module "tenant" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-tenant.git?ref=v1.0.0"
  tenant = { name = "cloud-prod" }
}

module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn                   = module.tenant.id # <-- the tenant's DN becomes the container's parent
  cloud_application_container = { name = "web-tier" }
}
```

</details>

<details><summary><strong>9 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to cloud-tenant management only —
# not a fabric-wide admin — for day-2 changes to an existing cloud tenant.
provider "aci" {
  # username    = "svc-cloud-tenant-admin"   # a tenant-admin role, write-scoped to
  #                                           # this tenant's security domain
  # private_key = var.apic_private_key        # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://cloudapic.example.com"
  # insecure    = false
}

module "cloud_app_container" {
  source                       = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn                    = module.tenant.id
  cloud_application_container  = { name = "web-tier" }
}
```

> 🔒 Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>10 · Wiring the container DN into a cloud EPG</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn                   = module.tenant.id
  cloud_application_container = { name = "web-tier" }
}

module "cloud_epg" {
  source                          = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"
  cloud_application_container_dn  = module.cloud_app_container.id # <-- this module's output becomes the EPG's parent
  cloud_epg                       = { name = "web-epg" }
}
```

</details>

<details><summary><strong>11 · Fully-annotated container (all available metadata)</strong></summary>

```hcl
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = module.tenant.id

  cloud_application_container = {
    name        = "web-tier"
    name_alias  = "Web Tier"
    description = "Cloud application container for the web tier"
  }
}
```

</details>

<details><summary><strong>12 · Separate containers per environment (dev / prod)</strong></summary>

```hcl
module "cloud_app_container_dev" {
  source                       = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn                    = module.tenant_dev.id
  cloud_application_container  = { name = "web-tier", description = "Development" }
}

module "cloud_app_container_prod" {
  source                       = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"
  tenant_dn                    = module.tenant_prod.id
  cloud_application_container  = { name = "web-tier", description = "Production" }
}
```

> 💡 Because the container's identity is scoped by its parent tenant DN, the same `name` can be reused safely across tenants that represent different environments.
</details>

<details><summary><strong>13 · 🏗️ End-to-end composition — tenant → cloud application container → cloud EPG</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller against a Cloud Network Controller;
  # insecure = false in production
}

# 1) The keystone tenant on the Cloud Network Controller.
module "tenant" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-tenant.git?ref=v1.0.0"
  tenant = { name = "cloud-prod", description = "Cloud production tenant" }
}

# 2) The cloud application container — this module.
module "cloud_app_container" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cloud-application-container.git?ref=v1.0.0"

  tenant_dn = module.tenant.id
  cloud_application_container = {
    name        = "web-tier"
    description = "Public-facing web tier"
  }
}

# 3) A cloud EPG created within the container.
module "cloud_epg" {
  source                         = "git::https://github.com/microsoftexpert/terraform-aci-cloud-epg.git?ref=v1.0.0"
  cloud_application_container_dn = module.cloud_app_container.id
  cloud_epg                      = { name = "web-epg" }
}

output "cloud_app_container_dn" { value = module.cloud_app_container.id }
```

> 🏗️ One tenant in; a cloud application container and its cloud EPGs out. This module is the single grouping construct every cloud EPG in the tenant nests under, mirroring how an on-premises application profile anchors application EPGs.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `tenant_dn` | `string` | ✅ | — | DN of the parent tenant (e.g. `module.tenant.id`), format `uni/tn-{name}`. |
| `cloud_application_container` | `object({...})` | ✅ | — | The container: `name` (required, immutable) plus the metadata tail this resource exposes. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "tenant_dn" {
  type = string
  # validation: must match ^uni/tn-
}

variable "cloud_application_container" {
  type = object({
    name        = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
    name_alias  = optional(string, null)                     # GUI display alias
    description = optional(string, null)                     # free-form description
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules)
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Cloud application container Distinguished Name (`uni/tn-{name}/cloudapp-{name}`) | Primary cross-module reference — pass as the parent DN to a cloud-epg module. |
| `name` | Cloud application container name | For composition / audit. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_cloud_applicationcontainer.this` is the single resource. Cloud EPGs that live under it are owned by their own module and reference this container by DN — keeping this module small and composable along the cloud MIT.
- **Classic (SDKv2) shape, not migrated.** Unlike migrated siblings in this suite, this resource has no typed `relation_to_*` attributes and no `annotations`/`tags` lists — it exposes only `name`, `tenant_dn`, `annotation`, `name_alias`, and `description`. The module models exactly that surface; nothing is invented.
- **Parent wiring uses `tenant_dn` deliberately.** This suite's general convention prefers a resource's current `parent_dn` over a deprecated `tenant_dn` where both exist; here the live schema exposes only `tenant_dn`, so that is the correct — and only — choice.
- **Immutable identity.** `cloud_application_container.name` is force-new: a rename destroys and recreates the container (and, server-side, any cloud EPGs under its DN). The two `validation` blocks reject names that violate the ACI length/character rules at plan time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation and sets no additional posture — there is no permissive knob on this keystone to loosen.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `cloud_application_container.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — this keystone carries no secret material; credentials are provider config. |
| Scope | Only the parent tenant DN is required; no fabric-wide or cross-tenant reach | n/a — this resource has no relation attributes to widen. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a Cloud Network Controller from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `cloud_application_container` object type, runs the `name` validations, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against a Cloud Network Controller covers these): DN validation of `tenant_dn`, APIC-side name-collision checks within the tenant, and the computed DN returned as `id`.

## 💬 Example Output

```text
$ terraform output
id   = "uni/tn-cloud-prod/cloudapp-web-tier"
name = "web-tier"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `cloud_application_container.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `cloud_application_container.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `tenant_dn must be a tenant DN of the form uni/tn-{name}` | `tenant_dn` was not a valid tenant DN | Pass the tenant module's `id` output (or a valid `uni/tn-{name}` DN). |
| Changing `name` wants to destroy/recreate the container | `cloud_application_container.name` is immutable (force-new) | Treat a rename as a migration; expect the container and its cloud EPGs to be replaced. |
| Apply fails with a resource-not-found / unsupported-controller error | Applied against an on-premises APIC instead of a Cloud Network Controller | Point the provider at a Cisco Cloud APIC (Cloud Network Controller); this resource is cloud-only. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the controller | `insecure = false` (correct) but no CA trust | Install the controller's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_cloud_applicationcontainer`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/cloud_applicationcontainer)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco Cloud APIC object model — class `cloudApp` (the cloud application container).
- Sibling modules: `terraform-aci-tenant`, `terraform-aci-cloud-epg`, `terraform-aci-cloud-context-profile`, `terraform-aci-cloud-external-epg`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
