locals {
  environment = "dev"
  location    = "eastus2"
  acr_sku     = "Basic"
  default_tags = {
    project = "infra"
  }
}
