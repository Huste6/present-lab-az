variable "server_name" { type = string }
variable "database_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "admin_username" {
  type    = string
  default = "sqladmin"
}
variable "tags" {
  type    = map(string)
  default = {}
}

# SQL Server configuration
variable "server_version" {
  type    = string
  default = "12.0"
}
variable "database_sku_name" {
  type    = string
  default = "Basic"
}
variable "public_network_access_enabled" {
  type    = bool
  default = false
}
variable "allow_all_firewall" {
  type    = bool
  default = false
}
