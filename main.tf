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
  profile = "connect-sandbox"

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "capitalrx"
      ManagedBy   = "terraform"
    }
  }
}

# ── DynamoDB ──────────────────────────────────────────────────────────────────
# Created first — no dependencies. TFN_Lookup Lambda reads from this table.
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
# Deploys sfInvokeAPI via AWS Serverless Application Repository.
# Secret shell is created here — credentials filled in manually post-deploy.
module "salesforce" {
  source      = "./modules/salesforce"
  environment = var.environment

  sf_host              = var.sf_host
  sf_username          = var.sf_username
  sf_version           = var.sf_version
  sf_adapter_namespace = var.sf_adapter_namespace
  sf_production        = var.sf_production
  logging_level        = var.sf_logging_level
}

# ── Lambda Functions ──────────────────────────────────────────────────────────
# TFN_Lookup, connect-routing, get-control-data
# Code lives in modules/lambda/functions/<name>/ — replace stubs before go-live.
module "lambda" {
  source      = "./modules/lambda"
  environment = var.environment
  aws_region  = var.aws_region

  tfn_inventory_table_name = module.dynamodb.tfn_inventory_table_name
  tfn_inventory_table_arn  = module.dynamodb.tfn_inventory_table_arn

  depends_on = [module.dynamodb]
}

# ── AWS Connect ───────────────────────────────────────────────────────────────
# Instance created here — no manual prerequisites.
module "connect" {
  source      = "./modules/connect"
  environment = var.environment
  aws_region  = var.aws_region
  aws_profile = var.aws_profile

  lambda_tfn_lookup       = module.lambda.tfn_lookup_arn
  lambda_sf_invoke_api    = module.salesforce.sf_invoke_api_arn
  lambda_connect_routing  = module.lambda.connect_routing_arn
  lambda_get_control_data = module.lambda.get_control_data_arn
  lambda_get_call_data    = module.lambda.get_call_data_arn

  kinesis_ctr_stream_arn   = module.kinesis.ctr_stream_arn
  kinesis_agent_stream_arn = module.kinesis.agent_stream_arn

  recordings_bucket_name = module.s3.recordings_bucket_name
  recordings_bucket_arn  = module.s3.recordings_bucket_arn
  prompts_bucket_name    = module.s3.prompts_bucket_name

  phone_numbers = var.phone_numbers

  depends_on = [module.s3, module.kinesis, module.lambda, module.salesforce]
}
