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

package testimpl

import (
	"os"
	"testing"

	"github.com/Azure/azure-sdk-for-go/sdk/azcore"
	"github.com/Azure/azure-sdk-for-go/sdk/azcore/arm"
	"github.com/Azure/azure-sdk-for-go/sdk/azcore/cloud"
	"github.com/Azure/azure-sdk-for-go/sdk/azcore/to"
	"github.com/Azure/azure-sdk-for-go/sdk/azidentity"
	"github.com/Azure/azure-sdk-for-go/sdk/resourcemanager/iothub/armiothub"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/launchbynttdata/lcaf-component-terratest/types"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

const expectedAuthenticationType = string(armiothub.AuthenticationTypeIdentityBased)

type endpointTestContext struct {
	client              *armiothub.ResourceClient
	resourceGroupName   string
	iothubName          string
	endpointName        string
	endpointURI         string
	entityPath          string
	alternateEntityPath string
}

func newEndpointTestContext(t *testing.T, ctx types.TestContext) endpointTestContext {
	t.Helper()

	subscriptionID := os.Getenv("ARM_SUBSCRIPTION_ID")
	require.NotEmpty(t, subscriptionID, "ARM_SUBSCRIPTION_ID must be set")

	credential, err := azidentity.NewDefaultAzureCredential(nil)
	require.NoError(t, err, "create Azure credential")

	client, err := armiothub.NewResourceClient(subscriptionID, credential, &arm.ClientOptions{
		ClientOptions: azcore.ClientOptions{Cloud: cloud.AzurePublic},
	})
	require.NoError(t, err, "create IoT Hub client")

	tfOptions := ctx.TerratestTerraformOptions()
	outputContext := t.Context()

	return endpointTestContext{
		client:              client,
		resourceGroupName:   terraform.OutputContext(t, outputContext, tfOptions, "resource_group_name"),
		iothubName:          terraform.OutputContext(t, outputContext, tfOptions, "iothub_name"),
		endpointName:        terraform.OutputContext(t, outputContext, tfOptions, "name"),
		endpointURI:         terraform.OutputContext(t, outputContext, tfOptions, "endpoint_uri"),
		entityPath:          terraform.OutputContext(t, outputContext, tfOptions, "entity_path"),
		alternateEntityPath: terraform.OutputContext(t, outputContext, tfOptions, "alternate_entity_path"),
	}
}

func TestComposableComplete(t *testing.T, ctx types.TestContext) {
	testCtx := newEndpointTestContext(t, ctx)

	updateEntityPath(t, testCtx, testCtx.alternateEntityPath)
	defer updateEntityPath(t, testCtx, testCtx.entityPath)

	endpoint := getEndpoint(t, testCtx)
	require.NotNil(t, endpoint.EntityPath)
	assert.Equal(t, testCtx.alternateEntityPath, *endpoint.EntityPath)
}

func TestComposableCompleteReadonly(t *testing.T, ctx types.TestContext) {
	testCtx := newEndpointTestContext(t, ctx)
	endpoint := getEndpoint(t, testCtx)

	require.NotNil(t, endpoint.Name)
	assert.Equal(t, testCtx.endpointName, *endpoint.Name)
	require.NotNil(t, endpoint.AuthenticationType)
	assert.Equal(t, expectedAuthenticationType, string(*endpoint.AuthenticationType))
	require.NotNil(t, endpoint.EndpointURI)
	assert.Equal(t, testCtx.endpointURI, *endpoint.EndpointURI)
	require.NotNil(t, endpoint.EntityPath)
	assert.Equal(t, testCtx.entityPath, *endpoint.EntityPath)
	assert.True(t, endpoint.ConnectionString == nil || *endpoint.ConnectionString == "")
}

func getEndpoint(t *testing.T, testCtx endpointTestContext) *armiothub.RoutingEventHubProperties {
	t.Helper()

	hub, err := testCtx.client.Get(t.Context(), testCtx.resourceGroupName, testCtx.iothubName, nil)
	require.NoError(t, err, "get IoT Hub")
	require.NotNil(t, hub.Properties)
	require.NotNil(t, hub.Properties.Routing)
	require.NotNil(t, hub.Properties.Routing.Endpoints)
	require.NotNil(t, hub.Properties.Routing.Endpoints.EventHubs)

	for _, endpoint := range hub.Properties.Routing.Endpoints.EventHubs {
		if endpoint != nil && endpoint.Name != nil && *endpoint.Name == testCtx.endpointName {
			return endpoint
		}
	}

	t.Fatalf("IoT Hub Event Hub endpoint %s was not found", testCtx.endpointName)
	return nil
}

func updateEntityPath(t *testing.T, testCtx endpointTestContext, entityPath string) {
	t.Helper()

	hub, err := testCtx.client.Get(t.Context(), testCtx.resourceGroupName, testCtx.iothubName, nil)
	require.NoError(t, err, "get IoT Hub before endpoint update")
	require.NotNil(t, hub.Properties)
	require.NotNil(t, hub.Properties.Routing)
	require.NotNil(t, hub.Properties.Routing.Endpoints)
	require.NotNil(t, hub.Properties.Routing.Endpoints.EventHubs)

	updated := false
	for _, endpoint := range hub.Properties.Routing.Endpoints.EventHubs {
		if endpoint != nil && endpoint.Name != nil && *endpoint.Name == testCtx.endpointName {
			endpoint.EntityPath = to.Ptr(entityPath)
			updated = true
		}
	}
	require.True(t, updated, "IoT Hub Event Hub endpoint %s was not found", testCtx.endpointName)

	poller, err := testCtx.client.BeginCreateOrUpdate(t.Context(), testCtx.resourceGroupName, testCtx.iothubName, hub.Description, nil)
	require.NoError(t, err, "begin update IoT Hub endpoint entity path")

	_, err = poller.PollUntilDone(t.Context(), nil)
	require.NoError(t, err, "complete update IoT Hub endpoint entity path")
}
