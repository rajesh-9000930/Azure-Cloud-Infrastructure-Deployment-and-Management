output "resource_group_name" {
  description = "Name of the deployed resource group."
  value       = azurerm_resource_group.main.name
}

output "vm_name" {
  description = "Name of the Linux virtual machine."
  value       = azurerm_linux_virtual_machine.main.name
}

output "public_ip_address" {
  description = "Public IPv4 address of the VM."
  value       = azurerm_public_ip.main.ip_address
}

output "website_url" {
  description = "Open this URL after cloud-init has installed Nginx."
  value       = "http://${azurerm_public_ip.main.ip_address}"
}

output "ssh_command" {
  description = "SSH command template for connecting to the VM."
  value       = "ssh -i <PATH_TO_PRIVATE_KEY> ${var.admin_username}@${azurerm_public_ip.main.ip_address}"
}

output "storage_account_name" {
  description = "Name of the private project storage account."
  value       = azurerm_storage_account.main.name
}
