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
  value       = module.iothub_endpoint_eventhub.id
}

output "name" {
  description = "Name of the IoT Hub Event Hub endpoint."
  value       = module.iothub_endpoint_eventhub.name
}

output "resource_group_name" {
  description = "Name of the example resource group."
  value       = module.resource_group.name
}

output "iothub_name" {
  description = "Name of the example IoT Hub."
  value       = module.iothub.name
}

output "authentication_type" {
  description = "Authentication type of the endpoint."
  value       = module.iothub_endpoint_eventhub.authentication_type
}

output "endpoint_uri" {
  description = "Event Hubs namespace URI configured on the endpoint."
  value       = module.iothub_endpoint_eventhub.endpoint_uri
}

output "entity_path" {
  description = "Event Hub name the endpoint routes to."
  value       = module.iothub_endpoint_eventhub.entity_path
}

output "alternate_entity_path" {
  description = "Second Event Hub name used to exercise an endpoint update."
  value       = module.eventhub_alternate.eventhub_name
}
