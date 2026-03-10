# terraform init -backend-config=envs/backend-prod.hcl
bucket         = "capitalrx-terraform-state-prod"
key            = "connect/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "capitalrx-terraform-locks-prod"
encrypt        = true
