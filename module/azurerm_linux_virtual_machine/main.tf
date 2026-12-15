data "azurerm_subnet" "subnets" {
  for_each = var.linux_virtual_machines

  name                 = each.value.subnet_name
  virtual_network_name = each.value.vnet_name
  resource_group_name  = each.value.rg_name
}

resource "azurerm_public_ip" "public_ips" {
  for_each = var.linux_virtual_machines

  name                = "${each.value.vm_name}-public-ip"
  resource_group_name = each.value.rg_name
  location            = each.value.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "nsgs" {
  for_each = var.linux_virtual_machines

  name                = "${each.value.vm_name}-nsg"
  location            = each.value.location
  resource_group_name = each.value.rg_name
}

resource "azurerm_network_security_rule" "allow_ssh" {
  for_each = var.linux_virtual_machines

  name                        = "allow-ssh"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = each.value.ssh_source_address_prefix
  destination_address_prefix  = "*"
  resource_group_name         = each.value.rg_name
  network_security_group_name = azurerm_network_security_group.nsgs[each.key].name
}

resource "azurerm_network_interface" "nics" {
  for_each = var.linux_virtual_machines

  name                = "${each.value.vm_name}-nic"
  location            = each.value.location
  resource_group_name = each.value.rg_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.subnets[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ips[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "nsg_associations" {
  for_each = var.linux_virtual_machines

  network_interface_id      = azurerm_network_interface.nics[each.key].id
  network_security_group_id = azurerm_network_security_group.nsgs[each.key].id
}

resource "azurerm_linux_virtual_machine" "vms" {
  for_each = var.linux_virtual_machines

  name                            = each.value.vm_name
  computer_name                   = each.value.vm_name
  resource_group_name             = each.value.rg_name
  location                        = each.value.location
  size                            = each.value.vm_size
  admin_username                  = each.value.admin_username
  admin_password                  = var.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.nics[each.key].id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}