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

resource "azurerm_iothub_endpoint_eventhub" "endpoint" {
  name                = var.name
  resource_group_name = var.resource_group_name
  iothub_id           = var.iothub_id
  authentication_type = var.authentication_type
  identity_id         = var.identity_id
  endpoint_uri        = var.endpoint_uri
  entity_path         = var.entity_path
  connection_string   = var.connection_string

  # Cross-variable checks belong here. A variable validation may only refer to
  # itself before Terraform 1.9, and the CI floor proves ~> 1.5.
  lifecycle {
    precondition {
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
}
