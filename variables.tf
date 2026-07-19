variable "tenant_dn" {
  type        = string
  description = <<-EOT
    Distinguished Name (DN) of the parent tenant this cloud application container
    is created under (e.g. module.tenant.id, DN format uni/tn-{name}). Wired to the
    cloud application container's tenant_dn. Required — a cloud application
    container cannot exist outside a tenant.
  EOT

  validation {
    condition     = can(regex("^uni/tn-", var.tenant_dn))
    error_message = "tenant_dn must be a tenant DN of the form uni/tn-{name}."
  }
}

variable "cloud_application_container" {
  description = <<-EOT
    The cloud application container to manage (resource
    aci_cloud_applicationcontainer, class cloudApp, DN
    uni/tn-{name}/cloudapp-{name}).

    A cloud application container is the cloud-policy grouping construct for a
    Cisco Cloud APIC (Cloud Network Controller) tenant — the cloud analog of an
    on-premises application profile. Cloud EPGs are created under its DN. The
    minimal call (only `name`) produces the safe object: the Terraform
    orchestrator annotation is preserved so the object is identifiable in APIC,
    and no permissive posture is introduced.

    object({
      name        = string                                     # REQUIRED. Container name; immutable — a change forces replacement. 1-64 chars.
      annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias  = optional(string, null)                     # Display alias shown in the APIC GUI.
      description = optional(string, null)                     # Free-form description.
    })
  EOT

  type = object({
    name        = string
    annotation  = optional(string, "orchestrator:terraform")
    name_alias  = optional(string, null)
    description = optional(string, null)
  })

  validation {
    condition     = length(var.cloud_application_container.name) >= 1 && length(var.cloud_application_container.name) <= 64
    error_message = "cloud_application_container.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.cloud_application_container.name))
    error_message = "cloud_application_container.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }
}
