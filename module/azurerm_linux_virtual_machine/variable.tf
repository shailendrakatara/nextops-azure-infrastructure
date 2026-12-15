variable "linux_virtual_machines" {
  type = map(any)
}

variable "admin_password" {
  type      = string
  sensitive = true
}