RG_NAME="demo-cli-rg"
LOCATION="westeurope"

az group create -n $RG_NAME -l $LOCATION

MONITOR_ID=$(az monitor account create -n Metrics$RANDOM -g $RG_NAME --query id -o tsv)
LOGS_ID=$(az monitor log-analytics workspace create -n Logs$RANDOM -g $RG_NAME --query id -o tsv)
GRAFANA_ID=$(az grafana create -n Grafana$RANDOM -g $RG_NAME --query id -o tsv)

az aks create -n demo-cli-aks -g $RG_NAME \
  --sku automatic \
  --azure-monitor-workspace-resource-id $MONITOR_ID \
  --workspace-resource-id $LOGS_ID \
  --grafana-resource-id $GRAFANA_ID