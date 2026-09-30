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

variable "logical_product_family" {
  description = "Logical product family used for resource naming."
  type        = string
  default     = "launch"
}

variable "logical_product_service" {
  description = "Logical product service used for resource naming."
  type        = string
  default     = "ioteh"
}

variable "class_env" {
  description = "Environment class used for resource naming."
  type        = string
  default     = "dev"
}

variable "instance_env" {
  description = "Numeric environment instance used for resource naming."
  type        = number
  default     = 0
}

variable "instance_resource" {
  description = "Numeric resource instance used for resource naming."
  type        = number
  default     = 0
}

variable "location" {
  description = "Azure region in which to deploy the example."
  type        = string
  default     = "eastus2"
}

variable "resource_names_map" {
  description = "Map of resource naming keys to cloud abbreviations and maximum lengths."
  type = map(object({
    name       = string
    max_length = number
  }))
}

variable "sku" {
  description = "SKU of the parent IoT Hub."
  type = object({
    name     = string
    capacity = number
  })
  default = {
    name     = "S1"
    capacity = 1
  }
}

variable "local_authentication_enabled" {
  description = "Whether the IoT Hub shared access policies are enabled."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Whether the IoT Hub accepts traffic from the public network."
  type        = bool
  default     = false
}

variable "min_tls_version" {
  description = "Minimum TLS version for the IoT Hub."
  type        = string
  default     = "1.2"
}

variable "namespace_sku" {
  description = "SKU of the parent Event Hubs namespace."
  type        = string
  default     = "Standard"
}

variable "namespace_capacity" {
  description = "Throughput units for the parent Event Hubs namespace."
  type        = number
  default     = 1
}

variable "namespace_public_network_access_enabled" {
  description = "Whether the Event Hubs namespace accepts traffic from the public network."
  type        = bool
  default     = true
}

variable "partition_count" {
  description = "Partition count for each example Event Hub."
  type        = number
  default     = 2
}

variable "message_retention" {
  description = "Message retention in days for each example Event Hub."
  type        = number
  default     = 1
}

variable "eventhub_status" {
  description = "Status of each example Event Hub."
  type        = string
  default     = "Active"
}

variable "authentication_type" {
  description = "Authentication type for the IoT Hub Event Hub endpoint."
  type        = string
  default     = "identityBased"
}

variable "identity_id" {
  description = "User-assigned identity ID for the endpoint. Null uses the IoT Hub system-assigned identity."
  type        = string
  default     = null
}

variable "connection_string" {
  description = "Event Hub connection string. Null when authentication_type is identityBased."
  type        = string
  default     = null
  sensitive   = true
}

variable "tags" {
  description = "Tags applied to example resources."
  type        = map(string)
  default     = {}
}
