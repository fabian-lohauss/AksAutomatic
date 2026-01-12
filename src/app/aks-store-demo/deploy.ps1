$RESOURCE_GROUP_NAME="demo-climon-13023-rg"
$CLUSTER_NAME="demo-climon-13023-aks"

az aks get-credentials --resource-group ${RESOURCE_GROUP_NAME} --name ${CLUSTER_NAME}

kubectl create ns aks-store-demo
kubectl apply -n aks-store-demo -f https://raw.githubusercontent.com/Azure-Samples/aks-store-demo/main/aks-store-ingress-quickstart.yaml

kubectl get pods -n aks-store-demo
kubectl get ingress store-front -n aks-store-demo --watch




# az group delete --name ${RESOURCE_GROUP_NAME} --yes --no-wait