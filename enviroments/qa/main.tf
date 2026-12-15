module "resource_group" {
  source = "../../module/azurerm_resource_group"

  resource_groups = var.resource_groups
}

module "virtual_network" {
  depends_on = [module.resource_group]

  source = "../../module/azurerm_virtual_network"

  virtual_networks = var.virtual_networks
}

module "subnet" {
  depends_on = [module.virtual_network]

  source = "../../module/azurerm_subnet"

  subnets = var.subnets
}

module "linux_virtual_machine" {
  depends_on = [module.subnet]

  source = "../../module/azurerm_linux_virtual_machine"

  linux_virtual_machines = var.linux_virtual_machines
  admin_password         = one(values(var.linux_virtual_machines)).admin_password
}

output "public_ip_addresses" {
  value = module.linux_virtual_machine.public_ip_addresses
}
