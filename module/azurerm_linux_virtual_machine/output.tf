output "public_ip_addresses" {
  value = {
    for name, ip in azurerm_public_ip.public_ips : name => ip.ip_address
  }
}
