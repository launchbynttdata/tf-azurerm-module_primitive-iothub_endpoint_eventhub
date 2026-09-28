// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

module "resource_names" {
  source  = "terraform.registry.launch.nttdata.com/module_library/resource_name/launch"
  version = "~> 2.0"

  for_each = var.resource_names_map

  logical_product_family  = var.logical_product_family
  logical_product_service = var.logical_product_service
  region                  = var.location
  class_env               = var.class_env
  cloud_resource_type     = each.value.name
  instance_env            = var.instance_env
  instance_resource       = var.instance_resource
  maximum_length          = each.value.max_length
  use_azure_region_abbr   = true
}

module "resource_group" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/resource_group/azurerm"
  version = "~> 1.0"

  name     = module.resource_names["resource_group"].minimal_random_suffix
  location = var.location

  tags = merge(var.tags, {
    resource_name = module.resource_names["resource_group"].standard
  })
}

module "eventhub_namespace" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/eventhub_namespace/azurerm"
  version = "~> 2.0"

  resource_group_name           = module.resource_group.name
  location                      = var.location
  namespace_name                = module.resource_names["eventhub_namespace"].minimal_random_suffix
  sku                           = var.namespace_sku
  capacity                      = var.namespace_capacity
  public_network_access_enabled = var.namespace_public_network_access_enabled

  tags = merge(var.tags, {
    resource_name = module.resource_names["eventhub_namespace"].standard
  })

  depends_on = [module.resource_group]
}

module "eventhub" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/eventhub/azurerm"
  version = "~> 2.0"

  eventhub_name       = module.resource_names["eventhub"].minimal_random_suffix
  namespace_name      = module.eventhub_namespace.namespace_name
  resource_group_name = module.resource_group.name
  partition_count     = var.partition_count
  message_retention   = var.message_retention
  status              = var.eventhub_status
}

module "eventhub_alternate" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/eventhub/azurerm"
  version = "~> 2.0"

  eventhub_name       = module.resource_names["eventhub_alternate"].minimal_random_suffix
  namespace_name      = module.eventhub_namespace.namespace_name
  resource_group_name = module.resource_group.name
  partition_count     = var.partition_count
  message_retention   = var.message_retention
  status              = var.eventhub_status
}

module "iothub" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/iothub/azurerm"
  version = "~> 2.1"

  name                          = module.resource_names["iothub"].minimal_random_suffix
  resource_group_name           = module.resource_group.name
  location                      = var.location
  sku                           = var.sku
  local_authentication_enabled  = var.local_authentication_enabled
  public_network_access_enabled = var.public_network_access_enabled
  min_tls_version               = var.min_tls_version
  identity = {
    identity_type = "SystemAssigned"
  }

  tags = merge(var.tags, {
    resource_name = module.resource_names["iothub"].standard
  })

  depends_on = [module.resource_group]
}

resource "azurerm_role_assignment" "sender" {
  scope                = module.eventhub.eventhub_id
  role_definition_name = "Azure Event Hubs Data Sender"
  principal_id         = module.iothub.principal_id
}

resource "azurerm_role_assignment" "sender_alternate" {
  scope                = module.eventhub_alternate.eventhub_id
  role_definition_name = "Azure Event Hubs Data Sender"
  principal_id         = module.iothub.principal_id
}

module "iothub_endpoint_eventhub" {
  source = "../.."

  name                = module.resource_names["iothub_endpoint_eventhub"].minimal_random_suffix
  resource_group_name = module.resource_group.name
  iothub_id           = module.iothub.id
  authentication_type = var.authentication_type
  identity_id         = var.identity_id
  endpoint_uri        = "sb://${module.eventhub_namespace.namespace_name}.servicebus.windows.net"
  entity_path         = module.eventhub.eventhub_name
  connection_string   = var.connection_string

  depends_on = [
    azurerm_role_assignment.sender,
    azurerm_role_assignment.sender_alternate,
  ]
}
