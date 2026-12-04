targetScope = 'resourceGroup'

@description('VM name')
param vmName string

@description('Azure region')
param location string = resourceGroup().location

@description('Admin username')
param adminUsername string

@secure()
@description('Admin password')
param adminPassword string

@description('Existing VNet name')
param vnetName string

@description('Existing Subnet name')
param subnetName string

@description('VM size')
param vmSize string = 'Standard_B2s'

@description('OS disk SKU')
@allowed([
  'Standard_LRS'
  'Premium_LRS'
  'StandardSSD_LRS'
])
param osDiskSku string = 'StandardSSD_LRS'

@description('Create public IP?')
param createPublicIp bool = true

@description('Image publisher')
param imagePublisher string = 'MicrosoftWindowsServer'

@description('Image offer')
param imageOffer string = 'WindowsServer'

@description('Image SKU')
param imageSku string = '2022-datacenter-azure-edition'

@description('Image version')
param imageVersion string = 'latest'

@description('Optional tags')
param tags object = {}

var nicName = '${vmName}-nic'
var pipName = '${vmName}-pip'

resource pip 'Microsoft.Network/publicIPAddresses@2023-09-01' = if (createPublicIp) {
  name: pipName
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
  tags: tags
}

resource nic 'Microsoft.Network/networkInterfaces@2023-09-01' = {
  name: nicName
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, subnetName)
          }
          publicIPAddress: createPublicIp ? {
            id: pip.id
          } : null
        }
      }
    ]
  }
  tags: tags
}

resource vm 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
    }
    storageProfile: {
      imageReference: {
        publisher: imagePublisher
        offer: imageOffer
        sku: imageSku
        version: imageVersion
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: osDiskSku
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            primary: true
          }
        }
      ]
    }
  }
  tags: tags
}

output vmId string = vm.id
output nicId string = nic.id
output publicIpId string = createPublicIp ? pip.id : ''
