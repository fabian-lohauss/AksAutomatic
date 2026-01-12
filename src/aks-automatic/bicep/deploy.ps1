# deploy main.bicep to Azure
param (
    [string]$location="westeurope",
    [string]$bicepFilePath = "./main.bicep"
)

$Random = if ($null -eq $Random) { Get-Random -Minimum 10000 -Maximum 99999 }
$BaseName = "demo-bicep-$Random"
$resourceGroupName = "$BaseName-rg"

# Ensure we're logged in
$ctx = Get-AzContext
if (-not $ctx) {
    throw "No Azure context found. Run Connect-AzAccount first."
}

# Get current signed-in user's objectId (Entra ID)
$user = Get-AzADUser -SignedIn
$userObjectId = $user.Id
Write-Host ("Using userObjectId: {0} ({1})" -f $userObjectId, $user.UserPrincipalName)

$rg = Get-AzResourceGroup -Name $resourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
    Write-Host "Creating resource group '$resourceGroupName' in location '$location'..."
    New-AzResourceGroup -Name $resourceGroupName -Location $location
} else {
    Write-Host "Resource group '$resourceGroupName' already exists."
}

Write-Host "Deploying Bicep file '$bicepFilePath' to resource group '$resourceGroupName'..."
New-AzResourceGroupDeployment `
    -ResourceGroupName $resourceGroupName `
    -TemplateFile $bicepFilePath `
    -baseName $BaseName `
    -userObjectId $userObjectId `
    -Verbose
Write-Host "Deployment completed."