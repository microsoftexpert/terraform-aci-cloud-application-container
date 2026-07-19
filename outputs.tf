output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the cloud application container —
    uni/tn-{tenant}/cloudapp-{name}. This is the primary cross-module reference:
    pass it as the parent input to a cloud EPG module created within this
    container.
  EOT
  value       = aci_cloud_applicationcontainer.this.id
}

output "name" {
  description = "The cloud application container name (cloudApp.name)."
  value       = aci_cloud_applicationcontainer.this.name
}
