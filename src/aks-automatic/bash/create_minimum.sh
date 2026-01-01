BASE_NAME="demo-climin-$RANDOM"
LOCATION="westeurope"
RESOURCE_GROUP_NAME="${BASE_NAME}-rg"
CLUSTER_NAME="${BASE_NAME}-aks"

az group create -n $RESOURCE_GROUP_NAME -l $LOCATION

# Create AKS cluster 
az aks create -n $CLUSTER_NAME -g $RESOURCE_GROUP_NAME \
  --sku automatic
