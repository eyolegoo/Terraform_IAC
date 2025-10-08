# Resource group
resource "azurerm_resource_group" "rg" {
  name     = local.rg_name
  location = local.location
  tags     = local.tags
}

# Virtual network and subnet
resource "azurerm_virtual_network" "vnet" {
  name                = "${local.name_prefix}-vnet"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = [local.address_space]
  tags                = local.tags
}

resource "azurerm_subnet" "subnet" {
  name                 = "${local.name_prefix}-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [local.subnet_prefix]
}

# Network Security Group with rules for SSH(22), HTTP(80), HTTPS(443)
resource "azurerm_network_security_group" "nsg" {
  name                = "${local.name_prefix}-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_network_security_rule" "ssh" {
  name                        = "allow-ssh-22"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "http" {
  name                        = "allow-http-80"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "https" {
  name                        = "allow-https-443"
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

# Public IP address
resource "azurerm_public_ip" "pip" {
  name                = "${local.name_prefix}-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

# Network Interface and NSG association
resource "azurerm_network_interface" "nic" {
  name                = "${local.name_prefix}-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }

  tags = local.tags
}

resource "azurerm_network_interface_security_group_association" "nic_nsg" {
  network_interface_id      = azurerm_network_interface.nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# Ubuntu 24.04 LTS VM (Standard_B1s) with SSH key
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "${local.name_prefix}-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = local.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [azurerm_network_interface.nic.id]

  # SSH auth
  admin_ssh_key {
    username   = var.admin_username
    public_key = file(var.ssh_public_key)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Ubuntu 24.04 LTS (Noble) Gen2
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-noble"
    sku       = "24_04-lts-gen2"
    version   = "latest"
  }

  computer_name = "${local.name_prefix}-vm"
  tags          = local.tags
}

# Bootstrap: install packages, clone/build React app, configure Nginx
resource "null_resource" "bootstrap" {
  depends_on = [azurerm_linux_virtual_machine.vm]

  provisioner "remote-exec" {
    inline = [
      # Update apt and install Node.js/npm and Nginx
      "sudo apt update",
      # The Ubuntu package name is nodejs (not 'node.js'); we install nodejs and npm explicitly.
      "sudo apt install -y nodejs npm",
      "sudo apt install -y nginx git",

      # Start/enable Nginx and show status
      "sudo systemctl start nginx",
      "sudo systemctl enable nginx",
      "sudo systemctl status nginx --no-pager || true",

      # Clone the React app
      "cd ~",
      "rm -rf my-react-app",
      "git clone ${var.react_repo_url}",
      "cd my-react_app || cd my-react-app",  # handle typo safety
      "cd src",

      # Edit App.js: set Deployed by and Date
      # Replace lines containing 'Deployed by' and 'Date' without changing other content
      "sudo sed -i 's#<h2>Deployed by: <strong>.*</strong></h2>#<h2>Deployed by: <strong>Godwin Williams</strong></h2>#' App.js",
      "sudo sed -i 's#<p>Date: <strong>.*</strong></p>#<p>Date: <strong>07/10/2025</strong></p>#' App.js",

      # Build the React app
      "cd ..",
      "sudo npm install",
      "sudo npm run build",

      # Deploy build files to Nginx web directory
      "sudo rm -rf /var/www/html/*",
      "sudo cp -r build/* /var/www/html/",
      "sudo chown -R www-data:www-data /var/www/html",
      "sudo chmod -R 755 /var/www/html",

      # Configure Nginx for SPA routing
      "echo 'server {\n    listen 80;\n    server_name _;\n    root /var/www/html;\n    index index.html;\n    location / {\n        try_files $uri /index.html;\n    }\n    error_page 404 /index.html;\n}' | sudo tee /etc/nginx/sites-available/default > /dev/null",

      # Restart Nginx
      "sudo systemctl restart nginx"
    ]

    connection {
      type        = "ssh"
      host        = azurerm_public_ip.pip.ip_address
      user        = var.admin_username
      private_key = file(var.ssh_private_key)
      timeout     = "10m"
    }
  }

  # Re-run if the VM changes or we switch workspaces
  triggers = {
    vm_id      = azurerm_linux_virtual_machine.vm.id
    workspace  = terraform.workspace
    app_source = var.react_repo_url
  }
}