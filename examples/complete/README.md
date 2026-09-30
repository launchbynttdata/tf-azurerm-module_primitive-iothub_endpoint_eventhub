# Complete example

This example creates a resource group, an S1 IoT Hub with a system-assigned identity and shared-access keys disabled, a Standard Event Hubs namespace, two Event Hubs, and one identity-based IoT Hub Event Hub endpoint. The hub identity is granted Azure Event Hubs Data Sender on both hubs.

## Usage

```hcl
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
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.5 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 3.117, < 5.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_eventhub"></a> [eventhub](#module\_eventhub) | terraform.registry.launch.nttdata.com/module_primitive/eventhub/azurerm | ~> 2.0 |
| <a name="module_eventhub_alternate"></a> [eventhub\_alternate](#module\_eventhub\_alternate) | terraform.registry.launch.nttdata.com/module_primitive/eventhub/azurerm | ~> 2.0 |
| <a name="module_eventhub_namespace"></a> [eventhub\_namespace](#module\_eventhub\_namespace) | terraform.registry.launch.nttdata.com/module_primitive/eventhub_namespace/azurerm | ~> 2.0 |
| <a name="module_iothub"></a> [iothub](#module\_iothub) | terraform.registry.launch.nttdata.com/module_primitive/iothub/azurerm | ~> 2.1 |
| <a name="module_iothub_endpoint_eventhub"></a> [iothub\_endpoint\_eventhub](#module\_iothub\_endpoint\_eventhub) | ../.. | n/a |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | terraform.registry.launch.nttdata.com/module_primitive/resource_group/azurerm | ~> 1.0 |
| <a name="module_resource_names"></a> [resource\_names](#module\_resource\_names) | terraform.registry.launch.nttdata.com/module_library/resource_name/launch | ~> 2.0 |

## Resources

| Name | Type |
|------|------|
| [azurerm_role_assignment.sender](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.sender_alternate](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_authentication_type"></a> [authentication\_type](#input\_authentication\_type) | Authentication type for the IoT Hub Event Hub endpoint. | `string` | `"identityBased"` | no |
| <a name="input_class_env"></a> [class\_env](#input\_class\_env) | Environment class used for resource naming. | `string` | `"dev"` | no |
| <a name="input_connection_string"></a> [connection\_string](#input\_connection\_string) | Event Hub connection string. Null when authentication\_type is identityBased. | `string` | `null` | no |
| <a name="input_eventhub_status"></a> [eventhub\_status](#input\_eventhub\_status) | Status of each example Event Hub. | `string` | `"Active"` | no |
| <a name="input_identity_id"></a> [identity\_id](#input\_identity\_id) | User-assigned identity ID for the endpoint. Null uses the IoT Hub system-assigned identity. | `string` | `null` | no |
| <a name="input_instance_env"></a> [instance\_env](#input\_instance\_env) | Numeric environment instance used for resource naming. | `number` | `0` | no |
| <a name="input_instance_resource"></a> [instance\_resource](#input\_instance\_resource) | Numeric resource instance used for resource naming. | `number` | `0` | no |
| <a name="input_local_authentication_enabled"></a> [local\_authentication\_enabled](#input\_local\_authentication\_enabled) | Whether the IoT Hub shared access policies are enabled. | `bool` | `false` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region in which to deploy the example. | `string` | `"eastus2"` | no |
| <a name="input_logical_product_family"></a> [logical\_product\_family](#input\_logical\_product\_family) | Logical product family used for resource naming. | `string` | `"launch"` | no |
| <a name="input_logical_product_service"></a> [logical\_product\_service](#input\_logical\_product\_service) | Logical product service used for resource naming. | `string` | `"ioteh"` | no |
| <a name="input_message_retention"></a> [message\_retention](#input\_message\_retention) | Message retention in days for each example Event Hub. | `number` | `1` | no |
| <a name="input_min_tls_version"></a> [min\_tls\_version](#input\_min\_tls\_version) | Minimum TLS version for the IoT Hub. | `string` | `"1.2"` | no |
| <a name="input_namespace_capacity"></a> [namespace\_capacity](#input\_namespace\_capacity) | Throughput units for the parent Event Hubs namespace. | `number` | `1` | no |
| <a name="input_namespace_public_network_access_enabled"></a> [namespace\_public\_network\_access\_enabled](#input\_namespace\_public\_network\_access\_enabled) | Whether the Event Hubs namespace accepts traffic from the public network. | `bool` | `true` | no |
| <a name="input_namespace_sku"></a> [namespace\_sku](#input\_namespace\_sku) | SKU of the parent Event Hubs namespace. | `string` | `"Standard"` | no |
| <a name="input_partition_count"></a> [partition\_count](#input\_partition\_count) | Partition count for each example Event Hub. | `number` | `2` | no |
| <a name="input_public_network_access_enabled"></a> [public\_network\_access\_enabled](#input\_public\_network\_access\_enabled) | Whether the IoT Hub accepts traffic from the public network. | `bool` | `false` | no |
| <a name="input_resource_names_map"></a> [resource\_names\_map](#input\_resource\_names\_map) | Map of resource naming keys to cloud abbreviations and maximum lengths. | <pre>map(object({<br/>    name       = string<br/>    max_length = number<br/>  }))</pre> | n/a | yes |
| <a name="input_sku"></a> [sku](#input\_sku) | SKU of the parent IoT Hub. | <pre>object({<br/>    name     = string<br/>    capacity = number<br/>  })</pre> | <pre>{<br/>  "capacity": 1,<br/>  "name": "S1"<br/>}</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to example resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_alternate_entity_path"></a> [alternate\_entity\_path](#output\_alternate\_entity\_path) | Second Event Hub name used to exercise an endpoint update. |
| <a name="output_authentication_type"></a> [authentication\_type](#output\_authentication\_type) | Authentication type of the endpoint. |
| <a name="output_endpoint_uri"></a> [endpoint\_uri](#output\_endpoint\_uri) | Event Hubs namespace URI configured on the endpoint. |
| <a name="output_entity_path"></a> [entity\_path](#output\_entity\_path) | Event Hub name the endpoint routes to. |
| <a name="output_id"></a> [id](#output\_id) | Terraform ID of the IoT Hub Event Hub endpoint. |
| <a name="output_iothub_name"></a> [iothub\_name](#output\_iothub\_name) | Name of the example IoT Hub. |
| <a name="output_name"></a> [name](#output\_name) | Name of the IoT Hub Event Hub endpoint. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Name of the example resource group. |
<!-- END_TF_DOCS -->
