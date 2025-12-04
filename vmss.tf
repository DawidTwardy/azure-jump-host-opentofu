resource "azurerm_linux_virtual_machine_scale_set" "this" {
  name                            = "azpkbc-lab09-vmss"
  resource_group_name             = "azpkbc-rg-advanced-labs"
  location                        = "francecentral"
  sku                             = "Standard_B1s"
  instances                       = 2
  admin_username                  = "azureuser"
  disable_password_authentication = true
  single_placement_group          = true
  overprovision                   = true
  priority                        = "Regular"
  provision_vm_agent              = true
  extensions_time_budget          = "PT1H30M"
  resilient_vm_creation_enabled   = false
  resilient_vm_deletion_enabled   = false
  do_not_run_extensions_on_overprovisioned_machines = false
  extension_operations_enabled    = true
  zone_balance                    = false
  max_bid_price                   = -1
  
  health_probe_id                 = azurerm_lb_probe.probe.id 

  custom_data                     = base64encode(templatefile("${path.module}/cloud-init-ip.tpl.yaml", {
    PUBLIC_IP = azurerm_public_ip.pip.fqdn
  }))

  source_image_id = data.azurerm_shared_image_version.jump_host.id

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    write_accelerator_enabled = false
  }

  network_interface {
    name    = "nic-vmss"
    primary = true

    ip_configuration {
      name                                     = "ipconfig"
      primary                                  = true
      subnet_id                                = data.azurerm_subnet.subnet.id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.backend_pool.id]
      version                                  = "IPv4"
    }
  }

  termination_notification {
    enabled = false
  }
}