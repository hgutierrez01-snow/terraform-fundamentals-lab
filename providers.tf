# Providers y restricciones de versiones

terraform {

  # Version minima de Terraform CLI
  required_version = ">= 1.5.0"

  required_providers {

    # Local Provider
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }

    # Random Provider
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }

  }
}