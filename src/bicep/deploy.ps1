# deploy main.bicep to Azure
param (
    [string]$location="westeurope",
    [string]$bicepFilePath = "./main.bicep"
)

$BaseName = "demo-bicep-$((Get-Random -Minimum 1000 -Maximum 9999))"
$resourceGroupName = "$BaseName-rg"

$rg = Get-AzResourceGroup -Name $resourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
    Write-Host "Creating resource group '$resourceGroupName' in location '$location'..."
    New-AzResourceGroup -Name $resourceGroupName -Location $location
} else {
    Write-Host "Resource group '$resourceGroupName' already exists."
}

Write-Host "Deploying Bicep file '$bicepFilePath' to resource group '$resourceGroupName'..."
New-AzResourceGroupDeployment -ResourceGroupName $resourceGroupName -TemplateFile $bicepFilePath -BaseName $BaseName -Verbose
Write-Host "Deployment completed."