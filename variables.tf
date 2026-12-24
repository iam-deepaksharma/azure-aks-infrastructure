variable "environment" {
  description = "Environment name: dev, qa, stage, prod."
  type        = string
  validation {
    condition     = contains(["dev", "qa", "stage", "prod"], var.environment)
    error_message = "environment must be dev, qa, stage, or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "project" {
  description = "Short project identifier used in resource names."
  type        = string
  default     = "platform"
}

variable "resource_group_name" {
  description = "Resource group name for this environment."
  type        = string
}

variable "aks_name" {
  description = "AKS cluster name. Must be unique within the resource group."
  type        = string
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version. Confirm availability in the target region before deployment."
  type        = string
}

variable "vnet_address_space" {
  type        = list(string)
  description = "VNet address spaces."
}

variable "aks_subnet_prefixes" {
  type        = list(string)
  description = "Dedicated subnet prefixes for AKS nodes."
}

variable "service_cidr" {
  type        = string
  description = "Kubernetes service CIDR; must not overlap with VNet or connected networks."
}

variable "dns_service_ip" {
  type        = string
  description = "DNS service IP inside service_cidr."
}

variable "pod_cidr" {
  type        = string
  description = "Pod CIDR for Azure CNI Overlay; must not overlap with connected networks."
}

variable "system_vm_size" {
  type        = string
  description = "VM size for the system node pool."
}

variable "system_node_count" {
  type        = number
  description = "Initial system node count."
}

variable "system_min_count" {
  type        = number
  description = "Minimum system node count."
}

variable "system_max_count" {
  type        = number
  description = "Maximum system node count."
}

variable "user_vm_size" {
  type        = string
  description = "VM size for the user node pool."
}

variable "user_node_count" {
  type        = number
  description = "Initial user node count."
}

variable "user_min_count" {
  type        = number
  description = "Minimum user node count."
}

variable "user_max_count" {
  type        = number
  description = "Maximum user node count."
}

variable "log_retention_days" {
  type        = number
  description = "Log Analytics retention in days."
  default     = 30
}

variable "api_server_authorized_ip_ranges" {
  type        = list(string)
  description = "Public IP CIDRs allowed to access the AKS API server."
}

variable "tags" {
  type        = map(string)
  description = "Additional resource tags."
  default     = {}
}
variable "aks_admin_group_object_ids" {
  description = "Microsoft Entra ID group object IDs for AKS administrators"
  type        = list(string)
}