variable "storage_account_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

# Storage configuration
variable "account_tier" {
  type    = string
  default = "Standard"
}
variable "account_replication_type" {
  type    = string
  default = "LRS"
}
variable "container_access_type" {
  type    = string
  default = "private"
}
variable "public_network_access_enabled" {
  type    = bool
  default = false
}
