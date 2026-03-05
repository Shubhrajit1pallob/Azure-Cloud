#######################################################
# Network Security Group
#######################################################

resource "azurerm_network_security_group" "tf_nsg" {
  name                = "terraform-nsg"
  resource_group_name = azurerm_resource_group.terraform_rg.name
  location            = azurerm_resource_group.terraform_rg.location

  security_rule {
    name                       = "ssh"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    environment = "Development"
  }
}

#######################################################
# Public IP
#######################################################

resource "azurerm_public_ip" "tf_pub_ip" {
  name                = "terraform-pub-ip"
  resource_group_name = azurerm_resource_group.terraform_rg.name
  location            = azurerm_resource_group.terraform_rg.location
  allocation_method   = "Static"
  sku                 = "Basic"
}

#######################################################
# Network Interface
#######################################################

resource "azurerm_network_interface" "tf_nic" {
  name                = "terraform-nic"
  resource_group_name = azurerm_resource_group.terraform_rg.name
  location            = azurerm_resource_group.terraform_rg.location

  ip_configuration {
    name                          = "terraform-ipconfig"
    subnet_id                     = azurerm_subnet.terraform_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.tf_pub_ip.id
  }
}


#######################################################
# Network Interface Security Group Association
#######################################################

resource "azurerm_network_interface_security_group_association" "tf_association" {
  network_interface_id      = azurerm_network_interface.tf_nic.id
  network_security_group_id = azurerm_network_security_group.tf_nsg.id
}


#######################################################
# Virtual Machine
#######################################################

resource "azurerm_linux_virtual_machine" "terraform_vm" {
  name                  = "terraform-vm"
  resource_group_name   = azurerm_resource_group.terraform_rg.name
  location              = azurerm_resource_group.terraform_rg.location
  network_interface_ids = [azurerm_network_interface.tf_nic.id]
  size                  = "Standard_B2ats_v2"
  admin_username        = "adminuser"

  admin_ssh_key {
    public_key = file("~/.ssh/azure_vm_key.pub") # SSH public key for the VM
    username   = "adminuser"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = { 
    environment = "Development"
    admin = "Development"
  }
}