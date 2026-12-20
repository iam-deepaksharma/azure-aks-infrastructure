# Caller identity is useful for audit/debug output and future RBAC assignments.
data "azurerm_client_config" "current" {}

# Example: reference an existing shared Key Vault without putting secret values
# into Terraform state. The pipeline identity needs permission to read secrets.
# Uncomment and set key_vault_name/key_vault_resource_group variables if required.
#
# data "azurerm_key_vault" "shared" {
#   name                = var.key_vault_name
#   resource_group_name = var.key_vault_resource_group
# }
