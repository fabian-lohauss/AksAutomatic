RESOURCE_GROUP_NAME="demo-rg"
CLUSTER_NAME="demo-aks"

az aks get-credentials --resource-group ${RESOURCE_GROUP_NAME} --name ${CLUSTER_NAME}

kubectl create ns aks-store-demo
kubectl apply -n aks-store-demo -f https://raw.githubusercontent.com/Azure-Samples/aks-store-demo/main/aks-store-ingress-quickstart.yaml


# az group delete --name ${RESOURCE_GROUP_NAME} --yes --no-wait