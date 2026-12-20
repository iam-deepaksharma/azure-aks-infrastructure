# STARTING TEMPLATE: verify all CIDRs, region, SKU, zones and capacity with your network/platform team before deployment.
environment                         = "stage"
location                            = "centralindia"
project                             = "myapp"
resource_group_name                 = "rg-myapp-stage"
aks_name                            = "aks-myapp-stage"
kubernetes_version                  = "1.32"
vnet_address_space                  = ["10.22.0.0/16"]
aks_subnet_prefixes                 = ["10.22.0.0/22"]
service_cidr                        = "10.32.0.0/16"
dns_service_ip                      = "10.32.0.10"
pod_cidr                            = "10.42.0.0/16"
system_vm_size                      = "Standard_D2s_v5"
system_node_count                   = 2
system_min_count                    = 2
system_max_count                    = 3
user_vm_size                        = "Standard_D2s_v5"
user_node_count                     = 2
user_min_count                      = 1
user_max_count                      = 4
log_retention_days                  = 30
api_server_authorized_ip_ranges     = []
tags = {
  Owner       = "platform-team"
  CostCenter  = "engineering"
}
