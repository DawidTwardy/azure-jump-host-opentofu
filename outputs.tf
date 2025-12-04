output "lb_public_ip" {
  value = azurerm_public_ip.pip.ip_address
}

output "lb_public_fqdn" {
  value = azurerm_public_ip.pip.fqdn
}

output "web_page_url" {
  value = "http://${azurerm_public_ip.pip.fqdn}"
}

output "ssh_command_ip" {
  value = "ssh azureuser@${azurerm_public_ip.pip.ip_address} -i ~/.ssh/id_ed25519"
}

output "ssh_command_fqdn" {
  value = "ssh azureuser@${azurerm_public_ip.pip.fqdn} -i ~/.ssh/id_ed25519"
}

output "vnet_name" {
  value = data.azurerm_virtual_network.vnet.name
}

output "subnet_name" {
  value = data.azurerm_subnet.subnet.name
}

output "nsg_name" {
  value = azurerm_network_security_group.jump_host_nsg.name
}