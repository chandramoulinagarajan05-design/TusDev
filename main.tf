  terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "3.102.0"
    }
  }

  backend "azurerm" {
  resource_group_name = "Remotestorage"
  storage_account_name = "storageremote"
  container_name = "sfcontainer"
  key = "terraform.tfstate"
}

  }

 
provider "azurerm" {
  features {}
    client_id = "28dc7585-90ef-49ef-bb10-d0acf68a3371"
    client_secret = "auu8Q~oZgA5YHodBhjSNxzYYfEryXnfmqwz0Pabe"
    subscription_id = "6caa4eee-5c5c-4bcb-a8b5-7e1a679d5aca"
    tenant_id = "49af5adb-a638-45d9-89c8-e3ec53613f19"
    skip_provider_registration = true
}

 

#resource group

module rg {
  source = "./modules/rg"
  rgname = var.rgname
  rglocation = var.rglocation

}


module network {
  source = "./modules/network"
  vnetname = var.vnetname
  subnetname = var.subnetname
  rgname = var.rgname
  rglocation = var.rglocation
  depends_on = [ 
    module.rg
    ]
}


module aks {
  source = "./modules/aks"
  vnetname = var.vnetname
  subnetid = module.network.subnetid
  rgname = var.rgname
  rglocation = var.rglocation
  envn = var.envn
  aksname = var.aksname
  aksdns = var.aksdns
  aksvmsize = var.aksvmsize
  aksnpvmsize = var.aksnpvmsize
  aksnpname = var.aksnpname
  aksnodedefault = var.aksnodedefault
  aksnpcount = var.aksnpcount
  role_definition_name = var.role_definition_name
  aksid = module.aks.aks_cluster_object_id
  rgid = module.rg.rgid
  depends_on = [
    module.network
  ]
}

module acr {
  source = "./modules/acr"
  rgname = var.rgname
  rglocation = var.rglocation
  acrname = var.acrname
  acrsku = var.acrsku
  
  depends_on = [
    module.aks
  ]

}

module sql {
  source = "./modules/sql"
  rgname = var.rgname
  rglocation = var.rglocation
  sqlname = var.sqlname
  sqlversion = var.sqlversion
  administrator_login = var.administrator_login
  administrator_login_password = var.administrator_login_password
  dbname = var.dbname
  envn = var.envn
  #server_id = module.sql.sql_server_id

  depends_on = [
    module.acr
  ]
}
