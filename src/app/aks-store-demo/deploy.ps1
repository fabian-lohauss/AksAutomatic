$ErrorActionPreference = "Stop"
$Instance="bicep-19360"
$RESOURCE_GROUP_NAME = "demo-$Instance-rg"
$CLUSTER_NAME = "demo-$Instance-aks"
$NAMESPACE = "aks-store-demo"
$MANIFEST_URL = "https://raw.githubusercontent.com/Azure-Samples/aks-store-demo/main/aks-store-ingress-quickstart.yaml"
$INGRESS_NAME = "store-front"

Write-Host "Getting AKS credentials for cluster '$CLUSTER_NAME' in resource group '$RESOURCE_GROUP_NAME'..."
az aks get-credentials --resource-group $RESOURCE_GROUP_NAME --name $CLUSTER_NAME --overwrite-existing | Out-Null

kubectl get namespace $NAMESPACE *> $null
if ($LASTEXITCODE -ne 0) {
    kubectl create namespace $NAMESPACE | Out-Null
}

kubectl apply -n $NAMESPACE -f $MANIFEST_URL

kubectl get pods -n $NAMESPACE

Write-Host "Waiting for ingress '$INGRESS_NAME' to get an IP address..."
kubectl wait --namespace $NAMESPACE --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' ingress/$INGRESS_NAME --timeout=20m 2>$null

if ($LASTEXITCODE -ne 0) {
    Write-Host "Waiting for ingress '$INGRESS_NAME' to get a hostname..."
    kubectl wait --namespace $NAMESPACE --for=jsonpath='{.status.loadBalancer.ingress[0].hostname}' ingress/$INGRESS_NAME --timeout=20m | Out-Null
}

kubectl get ingress $INGRESS_NAME -n $NAMESPACE


# az group delete --name ${RESOURCE_GROUP_NAME} --yes --no-wait