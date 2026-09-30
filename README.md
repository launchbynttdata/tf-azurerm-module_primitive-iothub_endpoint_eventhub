# tf-azurerm-module_primitive-iothub_endpoint_eventhub

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![License: CC BY-NC-ND 4.0](https://img.shields.io/badge/License-CC_BY--NC--ND_4.0-lightgrey.svg)](https://creativecommons.org/licenses/by-nc-nd/4.0/)

## Overview

This Terraform primitive manages one IoT Hub Event Hub endpoint (`azurerm_iothub_endpoint_eventhub`). It routes an existing IoT Hub to an existing Event Hub with either the hub managed identity or a connection string. The hub, Event Hub, and resource group belong in the calling stack.

## Usage

See the [complete example](examples/complete/) for an S1 hub with shared-access keys disabled and one identity-based endpoint.

```hcl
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

No modules.

## Resources

| Name | Type |
|------|------|
| [azurerm_iothub_endpoint_eventhub.endpoint](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/iothub_endpoint_eventhub) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_authentication_type"></a> [authentication\_type](#input\_authentication\_type) | How the hub authenticates to the Event Hub. identityBased uses the hub managed identity. keyBased uses connection\_string. | `string` | `"identityBased"` | no |
| <a name="input_connection_string"></a> [connection\_string](#input\_connection\_string) | Event Hub connection string. Required when authentication\_type is keyBased. | `string` | `null` | no |
| <a name="input_endpoint_uri"></a> [endpoint\_uri](#input\_endpoint\_uri) | Event Hubs namespace URI (sb://<namespace>.servicebus.windows.net). Required with entity\_path when authentication\_type is identityBased. | `string` | `null` | no |
| <a name="input_entity_path"></a> [entity\_path](#input\_entity\_path) | Event Hub name the endpoint routes to. Required with endpoint\_uri when authentication\_type is identityBased. | `string` | `null` | no |
| <a name="input_identity_id"></a> [identity\_id](#input\_identity\_id) | User-assigned identity ID used when authentication\_type is identityBased. Null uses the IoT Hub system-assigned identity. | `string` | `null` | no |
| <a name="input_iothub_id"></a> [iothub\_id](#input\_iothub\_id) | Resource ID of the IoT Hub that owns this endpoint. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the IoT Hub Event Hub endpoint. Unique across endpoint types on the hub. Reserved names are events, operationsMonitoringEvents, fileNotifications, and $default. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group of the Event Hub this endpoint routes to. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_authentication_type"></a> [authentication\_type](#output\_authentication\_type) | Authentication type used for the Event Hub endpoint. |
| <a name="output_endpoint_uri"></a> [endpoint\_uri](#output\_endpoint\_uri) | Event Hubs namespace URI. Null when authentication\_type is keyBased. |
| <a name="output_entity_path"></a> [entity\_path](#output\_entity\_path) | Event Hub name the endpoint routes to. Null when authentication\_type is keyBased. |
| <a name="output_id"></a> [id](#output\_id) | Terraform ID of the IoT Hub Event Hub endpoint. |
| <a name="output_iothub_id"></a> [iothub\_id](#output\_iothub\_id) | Resource ID of the IoT Hub that owns this endpoint. |
| <a name="output_name"></a> [name](#output\_name) | Name of the IoT Hub Event Hub endpoint. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | Resource group of the Event Hub this endpoint routes to. |
<!-- END_TF_DOCS -->

## Module Development

### Pre-Requisites

The following commands should be available on your system:

- `asdf` or `mise`
- `make`
- `python3` (for pre-commit)

Additionally, your `git` user and email must be configured. Run the `make configure` command from the root of the repository to ensure that you meet these requirements.

### Pre-Commit hooks

The [.pre-commit-config.yaml](.pre-commit-config.yaml) file defines certain pre-commit hooks that are relevant to Terraform and Golang, as well as some common linting tasks. These will be configured for you when you run the `make configure` command.

### Local Validation

You should validate the changes you make to any module locally, prior to pushing your changes in a branch to GitHub.

1. Ensure that you have run `make configure` successfully.

2. Ensure you are signed into the appropriate cloud provider (e.g. AWS or Azure) for the module under test in your current console session.

3. Run the Terraform and Golang linters with the following command:

```
make lint
```

4. Once you have satisfied the linters, the following command will build example infrastructure in your configured cloud, run the tests, and then tear down the infrastructure it created:

```
make test
```

The pre-commit validations, as well as the `make lint` and `make test` targets, will all be performed in CI. Running these validations locally prior to opening a PR helps ensure a smooth review and merge process.

### Review & Merge Process

Once your change has been tested locally and your branch pushed up, open a new Pull Request for your branch to the default (main) branch of this repository.

The title of your Pull Request will determine the version bump for this change, and the title must be in [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/#specification) format in order to merge. A breaking change will trigger a major version bump, a feature will trigger a minor version bump, and all other types will trigger a patch version bump.

Ensure your CI workflows are passing; seek approval from teammates and address any feedback; seek any explicit approvals required by the CODEOWNERS file. You may merge the PR as soon as all requirements are met, and a new release and tag will be automatically created for you.

### Automatic Updates

The shared configuration and workflow files in this repository are largely managed through the [launch-terraform-skeleton](https://github.com/launchbynttdata/launch-terraform-skeleton) repository. Outside of perhaps the `.gitignore` to account for specific files being generated by certain Terraform modules (e.g. Lambda functions), there should not be much cause to update these files on a per-repo basis, and making changes to them individually is discouraged.

If desired, you can check for and run these updates locally in a branch if you have the `copier` tool installed. Some example commands are included below:

```
# Check for updates, optionally checking prerelease versions
copier check-update [--prereleases]

# Run an update, using default answers if there are any. We use tasks, which requires --trust to be set.
copier update --defaults --trust [--prereleases]

# Recopy from the source, and --overwrite all templated files in the process
copier recopy --defaults --trust --overwrite [--prereleases]
```

Automatic updates will run through a scheduled workflow, and if the post-update tests are successful, the Pull Request created will automatically merge. Conflicts in the update or failures to test may leave a Pull Request outstanding, which needs to be addressed by a Launch Engineer.
