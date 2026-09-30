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

output "id" {
  description = "Terraform ID of the IoT Hub Event Hub endpoint."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.id
}

output "name" {
  description = "Name of the IoT Hub Event Hub endpoint."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.name
}

output "resource_group_name" {
  description = "Resource group of the Event Hub this endpoint routes to."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.resource_group_name
}

output "iothub_id" {
  description = "Resource ID of the IoT Hub that owns this endpoint."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.iothub_id
}

output "authentication_type" {
  description = "Authentication type used for the Event Hub endpoint."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.authentication_type
}

output "endpoint_uri" {
  description = "Event Hubs namespace URI. Null when authentication_type is keyBased."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.endpoint_uri
}

output "entity_path" {
  description = "Event Hub name the endpoint routes to. Null when authentication_type is keyBased."
  value       = azurerm_iothub_endpoint_eventhub.endpoint.entity_path
}
