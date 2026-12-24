locals {
  name_prefix = "${var.project}-${var.environment}"

  common_tags = merge(var.tags, {
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "Terraform"
  })

  vnet_name          = "${local.name_prefix}-vnet"
  aks_subnet_name    = "${local.name_prefix}-aks-subnet"
  log_workspace_name = "${local.name_prefix}-law"
}
