terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }

  required_version = ">= 1.6.0"
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_s3_bucket" "terraform_state" {
  bucket = "mkmuduli-ecommerce-terraform-state"

  tags = {
    Name        = "Ecommerce Terraform State"
    Environment = "shared"
    Purpose     = "terraform-state"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

output "terraform_state_bucket" {
  value = aws_s3_bucket.terraform_state.bucket
}