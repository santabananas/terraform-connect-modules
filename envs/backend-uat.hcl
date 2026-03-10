# terraform init -backend-config=envs/backend-uat.hcl
bucket         = "capitalrx-terraform-state-uat"
key            = "connect/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "capitalrx-terraform-locks-uat"
encrypt        = true
