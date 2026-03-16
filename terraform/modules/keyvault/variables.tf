variable "keyvault_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "db_connection_string" {
  type      = string
  sensitive = true
}
variable "app_service_identity" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

# Key Vault configuration
variable "sku_name" {
  type    = string
  default = "standard"
}
variable "purge_protection_enabled" {
  type    = bool
  default = false
}
variable "public_network_access_enabled" {
  type    = bool
  default = true
}
