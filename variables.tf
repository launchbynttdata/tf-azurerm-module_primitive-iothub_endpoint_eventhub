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

variable "name" {
  description = "Name of the IoT Hub Event Hub endpoint. Unique across endpoint types on the hub. Reserved names are events, operationsMonitoringEvents, fileNotifications, and $default."
  type        = string

  validation {
    condition = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$", var.name)) && !contains([
      "events",
      "operationsMonitoringEvents",
      "fileNotifications",
      "$default",
    ], var.name)
    error_message = "name must be 1 to 64 characters, start with a letter or number, and must not be a reserved endpoint name."
  }
}

variable "resource_group_name" {
  description = "Resource group of the Event Hub this endpoint routes to."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9._()-]{1,90}$", var.resource_group_name))
    error_message = "resource_group_name must be 1 to 90 characters and use letters, numbers, underscores, parentheses, hyphens, or periods."
  }
}

variable "iothub_id" {
  description = "Resource ID of the IoT Hub that owns this endpoint."
  type        = string

  validation {
    condition     = can(regex("^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft\\.Devices/[Ii]otHubs/[^/]+$", var.iothub_id))
    error_message = "iothub_id must be an IoT Hub resource ID."
  }
}

variable "authentication_type" {
  description = "How the hub authenticates to the Event Hub. identityBased uses the hub managed identity. keyBased uses connection_string."
  type        = string
  default     = "identityBased"

  validation {
    condition     = contains(["identityBased", "keyBased"], var.authentication_type)
    error_message = "authentication_type must be identityBased or keyBased."
  }

  validation {
    condition = (
      var.authentication_type == "identityBased" &&
      var.endpoint_uri != null &&
      var.entity_path != null &&
      var.connection_string == null
      ) || (
      var.authentication_type == "keyBased" &&
      var.connection_string != null &&
      var.endpoint_uri == null &&
      var.entity_path == null &&
      var.identity_id == null
    )
    error_message = "identityBased requires endpoint_uri and entity_path and forbids connection_string. keyBased requires connection_string and forbids endpoint_uri, entity_path, and identity_id."
  }
}

variable "identity_id" {
  description = "User-assigned identity ID used when authentication_type is identityBased. Null uses the IoT Hub system-assigned identity."
  type        = string
  default     = null

  validation {
    condition     = var.identity_id == null || can(regex("^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft.ManagedIdentity/userAssignedIdentities/[^/]+$", var.identity_id))
    error_message = "identity_id must be a user-assigned identity resource ID."
  }
}

variable "endpoint_uri" {
  description = "Event Hubs namespace URI (sb://<namespace>.servicebus.windows.net). Required with entity_path when authentication_type is identityBased."
  type        = string
  default     = null

  validation {
    condition     = var.endpoint_uri == null || can(regex("^sb://[A-Za-z0-9][A-Za-z0-9-]{4,48}[A-Za-z0-9]\\.servicebus\\.windows\\.net/?$", var.endpoint_uri))
    error_message = "endpoint_uri must be an sb://<namespace>.servicebus.windows.net URI."
  }
}

variable "entity_path" {
  description = "Event Hub name the endpoint routes to. Required with endpoint_uri when authentication_type is identityBased."
  type        = string
  default     = null

  validation {
    condition     = var.entity_path == null || can(regex("^[A-Za-z0-9][A-Za-z0-9._-]{0,255}$", var.entity_path))
    error_message = "entity_path must be an Event Hub name of 1 to 256 characters."
  }
}

variable "connection_string" {
  description = "Event Hub connection string. Required when authentication_type is keyBased."
  type        = string
  default     = null
  sensitive   = true
}
