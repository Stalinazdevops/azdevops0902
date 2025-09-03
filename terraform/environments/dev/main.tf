terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.110.0"
    }
  }
}

provider "azurerm" {
  features {}
}

locals {
  location     = var.location
  prefix       = var.prefix
  project_tags = { project = "fullstack-aks-extended-v2", env = var.env }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = "${local.prefix}-rg-${var.env}"
  location = local.location
  tags     = local.project_tags
}

resource "azurerm_log_analytics_workspace" "law" {
  name                = "${local.prefix}-law-${var.env}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.project_tags
}

resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.project_tags
}

resource "azurerm_key_vault" "kv" {
  name                       = "${local.prefix}-kv-${var.env}"
  location                   = azurerm_resource_group.rg.location
  resource_group_name        = azurerm_resource_group.rg.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
  tags                       = local.project_tags
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = "${local.prefix}-aks-${var.env}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = "${local.prefix}-${var.env}"

  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name       = "system"
    vm_size    = var.node_vm_size
    node_count = var.node_count
    type       = "VirtualMachineScaleSets"
    only_critical_addons_enabled = true
  }

  identity { type = "SystemAssigned" }

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id
  }

  azure_active_directory_role_based_access_control {
    managed = true
    admin_group_object_ids = var.aad_admin_group_ids
  }

  sku_tier = "Free"
  tags     = local.project_tags
}

resource "azurerm_role_assignment" "aks_to_acr" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}

output "acr_login_server" { value = azurerm_container_registry.acr.login_server }
output "aks_name"         { value = azurerm_kubernetes_cluster.aks.name }
output "rg_name"          { value = azurerm_resource_group.rg.name }
