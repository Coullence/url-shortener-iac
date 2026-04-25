terraform {
  backend "s3" {
    bucket = "collins-terraform-state-1777094791"
    key    = "eks/us-east-2/terraform.tfstate"
    region = "us-east-2"
  }
}