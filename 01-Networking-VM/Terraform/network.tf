resource "azurerm_resource_group" "terraform_rg" {
  name     = "terraform-rg"
  location = "westcentralus"
}

resource "azurerm_virtual_network" "terraform_vnet" {
  name                = "terraform-vnet"
  resource_group_name = azurerm_resource_group.terraform_rg.name
  location            = azurerm_resource_group.terraform_rg.location
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "terraform_subnet" {
  name                 = "terraform-subnet"
  resource_group_name  = azurerm_resource_group.terraform_rg.name
  virtual_network_name = azurerm_virtual_network.terraform_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}