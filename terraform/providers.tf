terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

locals {
  emulator_endpoint = "https://127.0.0.1:9297"
  emulator_dir      = pathexpand("~/.aws/emulator/9297")
}

provider "aws" {
  region = "us-east-1"

  custom_ca_bundle            = var.use_emulator ? "${local.emulator_dir}/ca.pem" : null
  shared_credentials_files    = var.use_emulator ? ["${local.emulator_dir}/emulator_credentials"] : null
  skip_credentials_validation = var.use_emulator ? true : null
  skip_metadata_api_check     = var.use_emulator ? true : null
  skip_region_validation      = var.use_emulator ? true : null

  dynamic "endpoints" {
    for_each = var.use_emulator ? [local.emulator_endpoint] : []
    content {
      ec2            = endpoints.value
      eks            = endpoints.value
      ecr            = endpoints.value
      elasticache    = endpoints.value
      iam            = endpoints.value
      secretsmanager = endpoints.value
      sts            = endpoints.value
    }
  }

  default_tags {
    tags = {
      Project = "barakat-2026-capstone"
    }
  }
}
