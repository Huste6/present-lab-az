variable "plan_name" { type = string }
variable "app_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "integration_subnet_id" { type = string }
variable "keyvault_name" { type = string }
variable "storage_account_name" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

# App Service configuration
variable "plan_os_type" {
  type    = string
  default = "Linux"
}
variable "plan_sku_name" {
  type    = string
  default = "P1v3"
}
variable "node_version" {
  type    = string
  default = "20-lts"
}
variable "storage_container_name" {
  type    = string
  default = "photos"
}
variable "public_network_access_enabled" {
  type    = bool
  default = false
}
