# terraform init -backend-config=envs/backend-sandbox.hcl
bucket         = "capitalrx-terraform-state-sandbox"
key            = "connect/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "capitalrx-terraform-locks-sandbox"
encrypt        = true
profile        = "connect-sandbox"
