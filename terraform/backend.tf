terraform {
  backend "s3" {
    bucket       = "bedrock-tfstate-altsoebar0260117"
    key          = "project-bedrock/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

# The S3 backend uses a lockfile to coordinate local and CI applies.
