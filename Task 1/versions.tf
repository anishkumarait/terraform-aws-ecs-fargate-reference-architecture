terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # backend "s3" {
  #   bucket         = "terraform-state"
  #   key            = "terraform.tfstate"
  #   region         = "eu-west-2"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region  = "eu-north-1"

  default_tags {
    tags = {
      Project   = "solve-intelligence"
      ManagedBy = "Terraform"
      Env       = "prod"
    }
  }
}
