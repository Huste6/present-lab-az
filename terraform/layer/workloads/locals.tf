locals {
  tags = {
    environment = "lab"
    project     = "lab-azure"
  }

  appgateway_name = "appgw-lab-azure"

  # AppGateway configuration
  appgateway_sku_name             = "Standard_v2"
  appgateway_sku_tier             = "Standard_v2"
  appgateway_sku_capacity         = 1
  appgateway_frontend_port        = 80
  appgateway_probe_path           = "/health"
  appgateway_probe_interval       = 30
  appgateway_probe_timeout        = 30
  appgateway_probe_threshold      = 3
  appgateway_probe_protocol       = "Https"
  appgateway_backend_http_port    = 443
  appgateway_backend_http_protocol = "Https"
  appgateway_backend_http_timeout = 60
  appgateway_routing_priority     = 100
}
