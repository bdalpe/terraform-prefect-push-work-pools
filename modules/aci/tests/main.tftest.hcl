mock_provider "azurerm" {
  mock_data "azurerm_resource_group" {
    defaults = {
      id       = "/subscriptions/12345678-1234-9876-4563-123456789012/resourceGroups/test-rg"
      name     = "test-rg"
      location = "eastus"
    }
  }

  mock_data "azurerm_role_definition" {
    defaults = {
      role_definition_id = "/subscriptions/12345678-1234-9876-4563-123456789012/providers/Microsoft.Authorization/roleDefinitions/b24988ac-6180-42a0-ab88-20f7382dd24c"
    }
  }

  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id                  = "/subscriptions/12345678-1234-9876-4563-123456789012/resourceGroups/test-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/prefect-test-pool"
      name                = "prefect-test-pool"
      location            = "eastus"
      resource_group_name = "test-rg"
    }
  }
}

