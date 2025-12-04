# Jump Host — Automated Deployment with OpenTofu on Azure

## 📘 Wprowadzenie
Niniejsze laboratorium przedstawia pełną automatyzację wdrożenia bezpiecznego **Jump Hosta (bastionu)** przy użyciu **OpenTofu** (open-source fork Terraform) na platformie **Microsoft Azure**. Jump host jest wdrażany jako **Virtual Machine Scale Set (VMSS)** umieszczony za **Load Balancerem**, co zapewnia skalowalność, odporność na awarie oraz pełną automatyzację infrastruktury.

## 🔍 Dlaczego jump-host zamiast Azure Bastion?
W laboratorium korzystamy z własnej maszyny wirtualnej pełniącej funkcję jump-hosta, zamiast korzystać z Azure Bastion.

### Zalety
| Zaleta | Opis |
|--------|------|
| 💰 Niższe koszty | Możliwość użycia tanich maszyn lub instancji spot |
| 🎓 Cele edukacyjne | Administracja systemem, hardening, praktyka SSH |
| 🔧 Elastyczność | Instalacja dowolnych narzędzi i pakietów |
| 💸 Idealne dla Azure for Students | Minimalne koszty przy pełnej funkcjonalności |
| 🔐 Praktyka bezpieczeństwa | Firewall, monitoring, SSH bez haseł |

### Porównanie kosztów miesięcznych (24/7)
| Usługa               | Koszt       |
|----------------------|------------|
| VM Standard_B1s      | ~8,64 USD  |
| Azure Bastion Basic  | ~136,80 USD|

## 🏗️ Architektura rozwiązania
| Element | Opis |
|---------|------|
| Internet | Public IP (Load Balancer) |
| Load Balancer | Azure Load Balancer |
| VM Scale Set | Linux + SSH |
| Virtual Network | Sieć wirtualna |
| Subnet | "subnet-a" |

## 📂 Struktura repozytorium
| Plik | Opis |
|------|------|
| `data.tf` | Definicje danych, np. obrazów VM |
| `lb.tf` | Load Balancer i konfiguracja sieci |
| `main.tf` | Główny plik konfiguracyjny |
| `outputs.tf` | Wyjścia, np. adresy publiczne |
| `providers.tf` | Konfiguracja providerów |
| `variables.tf` | Zmienne konfiguracyjne |
| `versions.tf` | Wersje OpenTofu i providerów |
| `vmss.tf` | Konfiguracja VM Scale Set |

## ⚙️ Technologia i wersje
| Komponent          | Wersja        | Plik                    |
|-------------------|---------------|------------------------|
| OpenTofu           | >= 1.0.0      | versions.tf            |
| AzureRM Provider   | 4.54.0        | providers.tf           |
| Obraz VM           | najnowszy Packer | data.tf               |
| Region             | francecentral | vmss.tf / lb.tf        |
| SSH key            | ~/.ssh/id_ed25519_az.pub | variables.tf |

## 🚀 Wymagania wstępne
| Wymaganie | Opis |
|-----------|------|
| OpenTofu CLI | Zainstalowany lokalnie |
| Azure CLI | Zainstalowany i zalogowany (`az login`) |
| Ręcznie utworzone zasoby | Resource Group, Virtual Network, Subnet |
| Klucz SSH | Zgodny z konfiguracją w `variables.tf` |

## 🛠️ Kroki wdrożenia

### 1. Utworzenie VNet i Subnet
> Region musi być `francecentral`.
```bash
az network vnet create \
  --resource-group azpkbc-rg-advanced-labs \
  --name azpkbc-vnet \
  --address-prefixes 10.0.0.0/16 \
  --location francecentral

az network vnet subnet create \
  --resource-group azpkbc-rg-advanced-labs \
  --vnet-name azpkbc-vnet \
  --name subnet-a \
  --address-prefixes 10.0.0.0/24
