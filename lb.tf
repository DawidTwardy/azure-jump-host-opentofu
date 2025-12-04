resource "azurerm_public_ip" "pip" {
  name                = "pip-minimal-jump-host"
  location            = "francecentral"
  resource_group_name = "azpkbc-rg-advanced-labs"
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  domain_name_label   = "azpkbc-lab09-jump-host-565469bf"

  tags = {
    owner     = "Xavras Wyżryn"
    project   = "azpkbc-lab09-jump-host"
    lab       = "09"
    group     = "14Kx"
    subgroup  = "K0x"
    environment = "dev"
  }
}

resource "azurerm_lb" "lb" {
  name                = "azpkbc-lab09-jump-host-lb"
  location            = "francecentral"
  resource_group_name = "azpkbc-rg-advanced-labs"
  sku                 = "Standard"
  sku_tier            = "Regional"

  frontend_ip_configuration {
    name                 = "frontend"
    public_ip_address_id = azurerm_public_ip.pip.id
  }

  tags = {
    owner     = "Xavras Wyżryn"
    project   = "azpkbc-lab09-jump-host"
    lab       = "09"
    group     = "14Kx"
    subgroup  = "K0x"
    environment = "dev"
  }
}

resource "azurerm_lb_backend_address_pool" "backend_pool" {
  loadbalancer_id = azurerm_lb.lb.id
  name            = "azpkbc-lab09-jump-host-lb-backend"
}

resource "azurerm_lb_probe" "probe" {
  loadbalancer_id     = azurerm_lb.lb.id
  name                = "azpkbc-lab09-jump-host-lb-probe"
  port                = 80
  protocol            = "Http"
  request_path        = "/"
  interval_in_seconds = 15
  number_of_probes    = 2
}

resource "azurerm_lb_rule" "rule" {
  loadbalancer_id                = azurerm_lb.lb.id
  name                           = "azpkbc-lab09-jump-host-lb-rule"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.backend_pool.id]
  probe_id                       = azurerm_lb_probe.probe.id
  idle_timeout_in_minutes        = 4
  load_distribution              = "Default"
  disable_outbound_snat          = false
}