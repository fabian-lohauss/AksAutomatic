$RESOURCE_GROUP_NAME="demo-climon-13023-rg"
$CLUSTER_NAME="demo-climon-13023-aks"

az aks get-credentials --resource-group $RESOURCE_GROUP_NAME --name $CLUSTER_NAME --overwrite-existing | Out-Null

kubectl apply -n aks-store-demo -f ./keda-demo-worker-scaled-object.yaml
