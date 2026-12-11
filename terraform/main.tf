terraform {
  required_version = "~> 1.17.0"
  required_providers {
    cloudstack = {
      source  = "cloudstack/cloudstack"
      version = "~> 0.5.0"
    }
  }
}

provider "cloudstack" {
  api_url    = "https://dku.kloud.zone/client/api"
  api_key    = var.api_key
  secret_key = var.secret_key
}

data "cloudstack_zone" "dku" {
  filter {
    name  = "name"
    value = "DKU"
  }
}
