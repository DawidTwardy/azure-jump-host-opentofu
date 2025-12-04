# Packer configuration for jump-host image build
# https://developer.hashicorp.com/packer/docs/templates/hcl_templates

variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
  default     = env("ARM_SUBSCRIPTION_ID")
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "project" {
  type        = string
  description = "Project name for the image"
  default     = "azpkbc-09b-jump-host"
}

variable "location" {
  type        = string
  description = "Azure region"
  default     = "francecentral"
}

variable "vm_prefix" {
  type        = string
  description = "VM name prefix"
}

variable "vm_size" {
  type        = string
  description = "VM size for build"
  default     = "Standard_B1s"
}

variable "gallery_name" {
  type        = string
  description = "Shared Image Gallery name"
  default     = "shared_image_gallery"
}

variable "image_name" {
  type        = string
  description = "Image definition name"
}

variable "image_version" {
  type        = string
  description = "Image version"
  default     = "1.0.0"
}

source "azure-arm" "debian" {
  use_azure_cli_auth = true

  subscription_id     = var.subscription_id
  resource_group_name = var.resource_group_name
  location            = var.location

  capture_name_prefix = var.vm_prefix
  managed_image_name  = "${var.vm_prefix}-base-image"
  managed_image_resource_group_name = var.resource_group_name

  // POPRAWKA: Zmieniono join("_", ...) na join("-", ...) aby uniknąć błędu InvalidDomainNameLabel w Azure
  temp_resource_group_name = join("-", [var.project, "packer", "temp", "rg" ])
  temp_compute_name        = join("-", [var.project, "packer", "temp", "vm" ])
  temp_nic_name            = join("-", [var.project, "packer", "temp", "nic" ])
  temp_os_disk_name        = join("-", [var.project, "packer", "temp", "osdisk" ])

  managed_image_zone_resilient       = true
  managed_image_storage_account_type = "Standard_LRS"

  shared_image_gallery_destination {
    subscription   = var.subscription_id
    resource_group = var.resource_group_name
    gallery_name   = var.gallery_name
    image_name     = var.image_name
    image_version  = var.image_version
  }

  os_type         = "Linux"
  image_publisher = "Debian"
  image_offer     = "debian-12"
  image_sku       = "12-gen2"
  image_version   = "latest"

  vm_size         = var.vm_size
  os_disk_size_gb = 32

  polling_duration_timeout = "15m"

  azure_tags = {
    environment = "build"
    project     = "azpkbc-lab09b-jump-host"
    lab         = "09"
    group       = "14Kx"
    subgroup    = "K0x"
    type        = "image"
    owner       = "Xavras Wyżryn"
    created_by  = "packer"
    created_at  = timestamp()
  }
}

# Build configuration
build {
  sources = ["source.azure-arm.debian"]

  # Setup sudo access for packer user
  provisioner "shell" {
    inline = [
      "echo 'packer ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/packer > /dev/null",
      "sudo chmod 0440 /etc/sudoers.d/packer"
    ]
  }

  # Upload scripts to the VM
  provisioner "file" {
    source      = "scripts/setup-system.sh"
    destination = "/tmp/setup-system.sh"
  }

  provisioner "file" {
    source      = "scripts/cleanup.sh"
    destination = "/tmp/cleanup.sh"
  }

  # Execute system setup script
  provisioner "shell" {
    environment_vars = ["SSH_PUBLIC_KEY=${local.ssh_public_key}"]
    inline = [
      "whoami",
      "chmod +x /tmp/setup-system.sh",
      "/tmp/setup-system.sh"
    ]
  }

  # Set SSH up
  provisioner "file" {
    source      = "scripts/ssh-config.sh"
    destination = "/tmp/ssh-config.sh"
  }

  # Execute cleanup script
  provisioner "shell" {
    inline = [
      "chmod +x /tmp/cleanup.sh",
      "/tmp/cleanup.sh"
    ]
  }

  # Post-processors
  post-processor "manifest" {
    output     = "packer-manifest.json"
    strip_path = true
  }

  post-processor "shell-local" {
    inline = [
      "echo 'Built image version: ${var.image_version}' > built_version.txt",
      "echo 'Build completed at $(date)' >> built_version.txt"
    ]
  }
}

locals {
  ssh_public_key = fileexists(pathexpand("~/.ssh/id_ed25519_az.pub")) ? file(pathexpand("~/.ssh/id_ed25519_az.pub")) : ""
}

packer {
  required_version = ">= 1.10.0"
  required_plugins {
    azure = {
      version = "~> 2.0"
      source  = "github.com/hashicorp/azure"
    }
  }
}