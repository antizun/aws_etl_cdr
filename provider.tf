terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region     = var.aws_region
  
  # CREDENTIALS HARDCODED AS REQUESTED
  # Replace these with your actual AWS keys
  access_key = "CHANGE_ME_ACCESS_KEY" 
  secret_key = "CHANGE_ME_SECRET_KEY"

  default_tags {
    tags = {
      Project     = "CDR-Processing"
      Environment = "Dev"
      ManagedBy   = "Terraform"
    }
  }
}
