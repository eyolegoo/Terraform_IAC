envs = {
  dev = {
    location           = "eastus"
    allowed_ssh_cidr   = "102.88.111.20/32"
    db_admin_user      = "Godwin"
    db_admin_password  = "Honeycomb@123"    # replace / or move to secret store for production
    db_app_user        = "epic_user"
    db_app_password    = "EpicbookApp@123"  # replace / or move to secret store
    db_name            = "bookstore"
    mysql_version      = "8.0"
    mysql_sku          = "Standard_B1ms"
    mysql_storage_mb   = 32768
    vm_size            = "Standard_B1s"
    vm_admin_username  = "azureuser"
    ssh_public_key     = "ssh-rsa AAAA... your public key here"
    tags = {
      owner = "Ariel"
    }
  }

  prod = {
    location           = "westeurope"
    allowed_ssh_cidr   = "102.88.111.20/32"
    db_admin_user      = "Godwin"
    db_admin_password  = "ReplaceWithStrongPassword"    # keep secret
    db_app_user        = "epic_user"
    db_app_password    = "ReplaceWithStrongPassword"    # keep secret
    db_name            = "bookstore"
    mysql_version      = "8.0"
    mysql_sku          = "Standard_B2ms"
    mysql_storage_mb   = 65536
    vm_size            = "Standard_B1ms"
    vm_admin_username  = "azureuser"
    ssh_public_key     = "ssh-rsa AAAA... your production public key here"
    tags = {
      owner = "Ariel"
    }
  }
}
