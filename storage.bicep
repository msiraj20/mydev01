```bicep
@description('Storage account name (3-24 chars, lowercase letters and numbers).')
param storageAccountName string

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Storage SKU.')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_RAGRS'
  'Standard_ZRS'
])
param skuName string = 'Standard_LRS'

resource stg 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: skuName
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

output storageAccountId string = stg.id
output storageAccountNameOut string = stg.name
```

Deploy:
```bash
az deployment group create \
  --resource-group <rg-name> \
  --template-file main.bicep \
  --parameters storageAccountName=<globally-unique-name>
```
