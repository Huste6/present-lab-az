variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "app_service_hostname" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

# AppGateway configuration
variable "sku_name" {
  type    = string
  default = "Standard_v2"
}
variable "sku_tier" {
  type    = string
  default = "Standard_v2"
}
variable "sku_capacity" {
  type    = number
  default = 1
}
variable "frontend_port" {
  type    = number
  default = 80
}
variable "probe_path" {
  type    = string
  default = "/health"
}
variable "probe_interval" {
  type    = number
  default = 30
}
variable "probe_timeout" {
  type    = number
  default = 30
}
variable "probe_unhealthy_threshold" {
  type    = number
  default = 3
}
variable "probe_protocol" {
  type    = string
  default = "Http"
}
variable "backend_http_port" {
  type    = number
  default = 80
}
variable "backend_http_protocol" {
  type    = string
  default = "Http"
}
variable "backend_http_timeout" {
  type    = number
  default = 60
}
variable "request_routing_priority" {
  type    = number
  default = 100
}
