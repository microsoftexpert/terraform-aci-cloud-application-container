# SCOPE.md — terraform-aci-cloud-application-container

## Design intent

This module manages a single Cisco ACI **cloud application container** (`aci_cloud_applicationcontainer`,
class `cloudApp`, DN `uni/tn-{name}/cloudapp-{name}`) — the cloud-policy grouping construct under a tenant
on a Cisco Cloud APIC (Cloud Network Controller). It is the cloud analog of an on-premises application
profile: it owns no forwarding or security policy of its own, but is the container cloud EPGs are created
under. This module keeps that container small, identifiable (the `orchestrator:terraform` annotation is
preserved), and secure by default, and emits the container DN that a cloud EPG module composes under.

## In scope

- `aci_cloud_applicationcontainer.this` — the cloud application container (single keystone). Includes the
  metadata tail this resource's live schema exposes: `annotation`, `name_alias`, `description`.

## Out of scope / consumed by DN

- The parent tenant — owned by `terraform-aci-tenant`, consumed as this container's `tenant_dn`.
- Cloud EPGs (`aci_cloud_epg`, class `cloudEPg`) created under this container — owned by
  `terraform-aci-cloud-epg` and consumed by wiring this module's `id` into that module's parent DN input.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `tenant_dn` | string (DN) | terraform-aci-tenant |
| `cloud_application_container` | object({ name, annotation, name_alias, description }) | caller |

## 🔑 Required APIC Roles & Privileges

- Role `tenant-admin` (or a custom role with **cloud-tenant-admin** write privilege) scoped to the tenant's
  security domain, to create/modify the cloud application container on a Cloud Network Controller.
- No additional read privileges are required beyond the parent tenant — this keystone carries no
  relationships to other objects.

## Cisco ACI Prerequisites

- A reachable **Cisco Cloud APIC (Cloud Network Controller)** — `aci_cloud_applicationcontainer` is
  supported only on that controller type, not the on-premises APIC — whose version is compatible with the
  `~> 2.20` provider, configured and authenticated by the caller (never in this module).
- In production, the provider set with `insecure = false` and proper CA trust (the provider default
  `insecure = true` is not a safe steady state).
- The parent tenant exists (`terraform-aci-tenant`, or a tenant already onboarded to the Cloud Network
  Controller) so the provider's DN validation passes.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Cloud application container DN (`uni/tn-{name}/cloudapp-{name}`) | terraform-aci-cloud-epg (as the parent DN for cloud EPGs created in this container) |
| `name` | Cloud application container name | composition / audit |

## Provider gotchas

- `name` is immutable (force-new) — a rename replaces the container and, server-side, the cloud EPGs
  created under its DN.
- `aci_cloud_applicationcontainer` is a **classic (SDKv2) resource that has not migrated** to the
  plugin-framework shape: the parent is wired through the **`tenant_dn`** attribute. Unlike migrated
  resources in this suite (which expose the newer `parent_dn` and deprecate `tenant_dn`), this resource's
  live schema exposes **only** `tenant_dn` — there is no `parent_dn` alternative to prefer here.
- This resource has no `annotations` / `tags` list attributes and no `relation_to_*` typed relations in its
  live schema — only the single `annotation` marker and the `name_alias` / `description` tail. Do not add
  fields this resource does not expose.
- This resource is **Cloud Network Controller only**; it does not exist on an on-premises (classic) APIC
  fabric — attempting to apply it against an on-premises controller fails.
- `validate_relation_dn` (provider default `true`) governs the parent `tenant_dn` reference — fix a missing
  tenant rather than disabling validation.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is
  `aci_cloud_applicationcontainer.this` and the container `id` (its DN) is emitted first for cross-module
  wiring.
- Per this suite's secure-by-default convention, the minimal call preserves the `orchestrator:terraform`
  annotation and introduces no permissive posture — there is no posture to loosen on this keystone.
- Per this suite's type-is-the-contract convention, `name` is length/character validated at plan time using
  this suite's standard ACI naming rule.
- Per this suite's scope convention, the container takes the tenant's DN as its only required parent input
  and no provider configuration — scope is the parent tenant's DN, and authentication is the caller's
  concern.
