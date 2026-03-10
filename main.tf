terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }

  backend "s3" {
    # Configured per-environment:
    # terraform init -backend-config=envs/backend-<env>.hcl
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "capitalrx"
      ManagedBy   = "terraform"
    }
  }
}

# ── IAM: Terraform user permissions ──────────────────────────────────────────
module "iam" {
  source              = "./modules/iam"
  environment         = var.environment
  aws_region          = var.aws_region
  terraform_user_name = var.terraform_user_name
}

# ── DynamoDB ──────────────────────────────────────────────────────────────────
module "dynamodb" {
  source      = "./modules/dynamodb"
  environment = var.environment
}

# ── S3 Buckets ────────────────────────────────────────────────────────────────
module "s3" {
  source      = "./modules/s3"
  environment = var.environment
  aws_region  = var.aws_region
}

# ── Kinesis Streams ───────────────────────────────────────────────────────────
module "kinesis" {
  source      = "./modules/kinesis"
  environment = var.environment
}

# ── Salesforce (SAR + Secrets Manager) ───────────────────────────────────────
# use_sar = false (staging): salesforce module skips SAR, creates only Secrets
#                            Manager shell. sf_invoke_api_arn from tfvars is used.
# use_sar = true  (uat/prod): salesforce module deploys full SAR stack + Secrets
#                             Manager. Connect flows depend on module output ARN.
module "salesforce" {
  source      = "./modules/salesforce"
  environment = var.environment
  use_sar     = var.use_sar

  sf_host              = var.sf_host
  sf_username          = var.sf_username
  sf_version           = var.sf_version
  sf_adapter_namespace = var.sf_adapter_namespace
  sf_production        = var.sf_production
  logging_level        = var.sf_logging_level

  depends_on = [module.iam]
}

# ── Resolve sfInvokeAPI ARN ───────────────────────────────────────────────────
# use_sar = true  → use ARN from SAR deployment (module output)
# use_sar = false → use ARN passed directly in tfvars (pre-existing Lambda)
locals {
  sf_invoke_api_arn = var.use_sar ? module.salesforce.sf_invoke_api_arn : var.sf_invoke_api_arn
}
# ── Service Quota Increase Requests ──────────────────────────────────────────
# Submits increase requests after the Connect instance is created.
# Only requests where desired value > current quota are submitted.
module "quotas" {
  source      = "./modules/quotas"
  environment = var.environment

  quota_concurrent_calls = var.quota_concurrent_calls
  quota_phone_numbers    = var.quota_phone_numbers
  quota_users            = var.quota_users
  quota_contact_flows    = var.quota_contact_flows
  quota_queues           = var.quota_queues
  quota_routing_profiles = var.quota_routing_profiles

  depends_on = [module.connect]
}
module "lambda" {
  source      = "./modules/lambda"
  environment = var.environment
  aws_region  = var.aws_region

  tfn_inventory_table_name = module.dynamodb.tfn_inventory_table_name
  tfn_inventory_table_arn  = module.dynamodb.tfn_inventory_table_arn

  depends_on = [module.dynamodb]
}

# ── AWS Connect ───────────────────────────────────────────────────────────────
module "connect" {
  source      = "./modules/connect"
  environment = var.environment
  aws_region  = var.aws_region
  aws_profile = var.aws_profile

  lambda_tfn_lookup       = module.lambda.tfn_lookup_arn
  lambda_sf_invoke_api    = local.sf_invoke_api_arn
  lambda_connect_routing  = module.lambda.connect_routing_arn
  lambda_get_control_data = module.lambda.get_control_data_arn
  lambda_get_call_data    = module.lambda.get_call_data_arn

  kinesis_ctr_stream_arn   = module.kinesis.ctr_stream_arn
  kinesis_agent_stream_arn = module.kinesis.agent_stream_arn

  recordings_bucket_name = module.s3.recordings_bucket_name
  recordings_bucket_arn  = module.s3.recordings_bucket_arn
  prompts_bucket_name    = module.s3.prompts_bucket_name

  phone_numbers = var.phone_numbers

  connect_view_arn          = var.connect_view_arn

  depends_on = [module.s3, module.kinesis, module.lambda, module.salesforce]
}
