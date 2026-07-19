# ── Keystone: the cloud application container ─────────────────────────────────
# The cloud application container (cloudApp) is the cloud-policy grouping
# construct under a tenant on a Cisco Cloud APIC (Cloud Network Controller); its
# id is the Distinguished Name uni/tn-{tenant}/cloudapp-{name}. `name` is
# immutable — a change forces a new container. This resource has not migrated to
# the plugin-framework shape: the parent is wired through the classic tenant_dn
# attribute (the only parent-reference attribute the live schema exposes for this
# resource — there is no parent_dn alternative here), and there are no typed
# relation_to_* or annotations/tags list attributes to render.
resource "aci_cloud_applicationcontainer" "this" {
  tenant_dn = var.tenant_dn
  name      = var.cloud_application_container.name

  annotation  = var.cloud_application_container.annotation
  name_alias  = var.cloud_application_container.name_alias
  description = var.cloud_application_container.description
}
