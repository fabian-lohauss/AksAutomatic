BASE_NAME="demo-climon-$RANDOM"
LOCATION="westeurope"
RESOURCE_GROUP_NAME="${BASE_NAME}-rg"
CLUSTER_NAME="${BASE_NAME}-aks"

az group create -n $RESOURCE_GROUP_NAME -l $LOCATION

MONITOR_ID=$(az monitor account create -n "${BASE_NAME}-mon" -g $RESOURCE_GROUP_NAME --query id -o tsv)
LOGS_ID=$(az monitor log-analytics workspace create -n "${BASE_NAME}-law" -g $RESOURCE_GROUP_NAME --query id -o tsv)
GRAFANA_ID=$(az grafana create -n "${BASE_NAME}-gra" -g $RESOURCE_GROUP_NAME --query id -o tsv)

# Create AKS cluster with monitoring and Grafana integration
az aks create -n $CLUSTER_NAME -g $RESOURCE_GROUP_NAME \
  --sku automatic \
  --azure-monitor-workspace-resource-id $MONITOR_ID \
  --workspace-resource-id $LOGS_ID # \
  # --grafana-resource-id $GRAFANA_ID
