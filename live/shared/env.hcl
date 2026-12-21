locals {
  environment = "shared"
  location    = "eastus2"
  acr_sku     = "Basic"
  default_tags = {
    project = "infra"
  }
}
