if (-not $RANDOM) { $RANDOM = Get-Random -Minimum 10000 -Maximum 99999 }
$BASE_NAME = "demo-clipri-$RANDOM"
$LOCATION = "westeurope"
$RESOURCE_GROUP_NAME = "${BASE_NAME}-rg"
$CLUSTER_NAME = "${BASE_NAME}-aks"
$IDENTITY_NAME = "${BASE_NAME}-uami"
$VNET_NAME = "${BASE_NAME}-vnet"
$SUBSCRIPTION_ID = $(az account show --query id -o tsv)

az group create -n $RESOURCE_GROUP_NAME -l $LOCATION

az network vnet create --name ${VNET_NAME} --resource-group ${RESOURCE_GROUP_NAME} --location ${LOCATION} --address-prefixes 172.19.0.0/16
az network vnet subnet create --resource-group ${RESOURCE_GROUP_NAME} --vnet-name ${VNET_NAME} --name apiServerSubnet --delegations Microsoft.ContainerService/managedClusters --address-prefixes 172.19.0.0/28
az network vnet subnet create --resource-group ${RESOURCE_GROUP_NAME} --vnet-name ${VNET_NAME} --name clusterSubnet --address-prefixes 172.19.1.0/24

az identity create --resource-group ${RESOURCE_GROUP_NAME} --name ${IDENTITY_NAME} --location ${LOCATION}
$IDENTITY_PRINCIPAL_ID=$(az identity show --resource-group ${RESOURCE_GROUP_NAME} --name ${IDENTITY_NAME} --query principalId -o tsv)
az role assignment create --scope "/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP_NAME}/providers/Microsoft.Network/virtualNetworks/${VNET_NAME}" --role "Network Contributor" --assignee ${IDENTITY_PRINCIPAL_ID}

# Create AKS cluster with private cluster configuration
az aks create --resource-group ${RESOURCE_GROUP_NAME} --name ${CLUSTER_NAME} --location ${LOCATION} `
--apiserver-subnet-id "/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP_NAME}/providers/Microsoft.Network/virtualNetworks/${VNET_NAME}/subnets/apiServerSubnet" `
--vnet-subnet-id "/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP_NAME}/providers/Microsoft.Network/virtualNetworks/${VNET_NAME}/subnets/clusterSubnet" `
--assign-identity "/subscriptions/${SUBSCRIPTION_ID}/resourcegroups/${RESOURCE_GROUP_NAME}/providers/Microsoft.ManagedIdentity/userAssignedIdentities/${IDENTITY_NAME}" `
--sku automatic `
--enable-private-cluster `
--no-ssh-key
