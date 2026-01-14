az config set extension.dynamic_install_allow_preview=true
az extension add --name aks-preview
az extension add --name amg
az extension add --name k8s-extension

az feature register --namespace Microsoft.ContainerService --name EnableAPIServerVnetIntegrationPreview
az feature register --namespace Microsoft.ContainerService --name NRGLockdownPreview
az feature register --namespace Microsoft.ContainerService --name SafeguardsPreview
az feature register --namespace Microsoft.ContainerService --name NodeAutoProvisioningPreview
az feature register --namespace Microsoft.ContainerService --name DisableSSHPreview
az feature register --namespace Microsoft.ContainerService --name AutomaticSKUPreview
az feature register --namespace Microsoft.ContainerService --name AKS-AutomaticHostedSystemProfilePreview 
az provider register --namespace Microsoft.ContainerService
echo "Registered required Azure features for AKS Automatic SKU."

sudo az aks install-cli