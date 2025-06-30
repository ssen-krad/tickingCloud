terraform {
  backend "azurerm" {
    /*This project uses a remote Azure backend for Terraform state.  
    Do not commit backend config files to version control.
    To initialize the backend for your environment, create a file named `backend-qa.conf` (or similar or use env vars) with the following content:
    subscription_id = "<your-subscription-id>" 
    resource_group_name = "<your-resource-group>" 
    storage_account_name = "<your-storage-account>" 
    container_name = "<your-container>" 
    key = "<file-name>"
    */
  }

}
