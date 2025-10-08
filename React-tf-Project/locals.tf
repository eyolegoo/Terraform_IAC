locals {
  env             = terraform.workspace
  env_cfg         = var.env_settings[local.env]
  location        = local.env_cfg.location
  vm_size         = local.env_cfg.vm_size
  address_space   = local.env_cfg.address_space
  subnet_prefix   = local.env_cfg.subnet_prefix

  name_prefix     = "react-${local.env}"
  rg_name         = "react-app-rg-${local.env_cfg.rg_suffix}"

  tags = merge(
    var.tags_base,
    local.env_cfg.extra_tags,
    {
      stack = "react-vm"
      env   = local.env
    }
  )
}