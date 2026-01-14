BASE_NAME="demo-climsn-$RANDOM"
LOCATION="westeurope"
RESOURCE_GROUP_NAME="${BASE_NAME}-rg"
CLUSTER_NAME="${BASE_NAME}-aks"

az group create -n $RESOURCE_GROUP_NAME -l $LOCATION

# Create AKS cluster with managed system node pool
# * Windows nodes aren't supported.
# * The Istio-based service mesh add-on for AKS isn't supported.
# * Migrations between AKS Automatic clusters and AKS Automatic clusters with managed system node pools aren't supported.
# * AKS Automatic clusters in a custom virtual network (VNet) with managed system node pools aren't supported.

az aks create --resource-group $RESOURCE_GROUP_NAME --name $CLUSTER_NAME \
  --generate-ssh-keys \
  --sku automatic \
  --enable-hosted-system \
  --location $LOCATION

