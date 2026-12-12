terraform {
  backend "s3" {
    bucket       = "ironhack-project1-alesfrsn-tfstate-ef572a4e"
    key          = "infrastructure/terraform.tfstate"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
