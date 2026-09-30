logical_product_family  = "launch"
logical_product_service = "ioteh"
class_env               = "dev"
instance_env            = 0
instance_resource       = 0
location                = "eastus2"

resource_names_map = {
  resource_group = {
    name       = "rg"
    max_length = 80
  }
  iothub = {
    name       = "iothub"
    max_length = 50
  }
  eventhub_namespace = {
    name       = "evhns"
    max_length = 50
  }
  eventhub = {
    name       = "evh"
    max_length = 50
  }
  eventhub_alternate = {
    name       = "evh"
    max_length = 50
  }
  iothub_endpoint_eventhub = {
    name       = "ioteh"
    max_length = 64
  }
}

sku = {
  name     = "S1"
  capacity = 1
}

local_authentication_enabled            = false
public_network_access_enabled           = false
min_tls_version                         = "1.2"
namespace_sku                           = "Standard"
namespace_capacity                      = 1
namespace_public_network_access_enabled = true
partition_count                         = 2
message_retention                       = 1
eventhub_status                         = "Active"
authentication_type                     = "identityBased"
identity_id                             = null
connection_string                       = null

tags = {
  Environment = "test"
  Terraform   = "true"
}
