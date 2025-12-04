data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "rg" {
  name = "azpkbc-rg-advanced-labs"
}

data "azurerm_virtual_network" "vnet" {
  name                = "azpkbc-vnet"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_subnet" "subnet" {
  name                 = "subnet-a"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg.name
}

data "azurerm_shared_image_version" "jump_host" {
  name                    = "latest"
  image_name              = "azpkbc-lab09b-jump-host"
  gallery_name            = "shared_image_gallery"
  resource_group_name     = data.azurerm_resource_group.rg.name
}