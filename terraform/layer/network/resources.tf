module "vnet" {
  source              = "../../modules/vnet"
  vnet_name           = local.vnet_name
  location            = data.terraform_remote_state.foundation.outputs.location
  resource_group_name = data.terraform_remote_state.foundation.outputs.rg_name
  address_space       = local.address_space
  tags                = local.tags
  subnets             = local.subnets
}

module "private_dns" {
  source              = "../../modules/private_dns"
  resource_group_name = data.terraform_remote_state.foundation.outputs.rg_name
  vnet_id             = module.vnet.vnet_id
  tags                = local.tags

  dns_zones = local.private_dns_zones
}
