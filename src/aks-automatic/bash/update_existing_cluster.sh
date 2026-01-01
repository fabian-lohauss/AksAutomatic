BASE_NAME="demo-cli-$RANDOM"
RESOURCE_GROUP_NAME="${BASE_NAME}-rg"
CLUSTER_NAME="${BASE_NAME}-aks"

# Update an existing cluster from the Base SKU to the Automatic SKU
az aks update --resource-group $RESOURCE_GROUP_NAME --name $CLUSTER_NAME --sku Automatic