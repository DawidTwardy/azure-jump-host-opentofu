variable "ARM_SA_TFSTATE_NAME" {
  description = "Nazwa Storage Account dla backendu stanu Terraform"
  type        = string
  nullable    = false
  # from ENV
}

// Zmienne dla konfiguracji maszyny i kluczy
variable "vm_admin_username" {
  description = "Nazwa użytkownika administratora dla VM/VMSS"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Ścieżka do pliku klucza publicznego SSH"
  type        = string
  default     = "~/.ssh/id_ed25519_az.pub"
}

variable "os_disk_storage_type" {
  description = "Typ konta magazynu dla dysku OS (np. Standard_LRS)"
  type        = string
  default     = "Standard_LRS"
}

variable "data_disk_size_gb" {
  description = "Rozmiar dysku danych w GB (0 = brak)"
  type        = number
  default     = 0
}

variable "default_tags" {
  description = "Typowe tagi dla zasobów."
  type        = map(string)
  default = {
    environment = "dev"
    project     = "prc-lab"
    lab         = "09"
    group       = "14Kx"
    subgroup    = "K0x"
    owner       = "Xavras Wyżryn"
  }
}

variable "project" {
  description = "Nazwa projektu"
  type        = string
  default     = "azpkbc-lab09-jump-host"
}

variable "resource_group_name" {
  description = "Nazwa istniejącej grupy zasobów dla laboratoriów zwiazanych z VM"
  type        = string
  nullable    = false
  default     = "azpkbc-rg-advanced-labs"
}

// NOWE zmienne dla VMSS (Listing 10.2)
variable "vmss_name" {
  description = "Nazwa Virtual Machine Scale Set"
  type        = string
  default     = "azpkbc-lab09-vmss"
}

variable "instance_count" {
  description = "Początkowa liczba instancji w Scale Set"
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 10
    error_message = "Liczba instancji musi być między 1 a 10"
  }
}

variable "minimum_instances" {
  description = "Minimalna liczba instancji dla autoscaling"
  type        = number
  default     = 1
}

variable "maximum_instances" {
  description = "Maksymalna liczba instancji dla autoscaling"
  type        = number
  default     = 5
}
variable "vm_size" {
  description = "Rozmiar VM (jednostka SKU) dla instancji VMSS"
  type        = string
  default     = "Standard_B1s"
}