##############################################################################
# Sandbox Environment
# Fully self-contained: deploys stub Lambdas + Connect instance
#
# Phone numbers are disabled in sandbox — number pool unavailable in shared
# account. UAT and prod will claim numbers against their own instances.
##############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }

  # Uncomment once your S3 state bucket is created
  # backend "s3" {
  #   bucket         = "capitalrx-tfstate-sandbox"
  #   key            = "connect/sandbox/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-state-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Environment = "sandbox"
      ManagedBy   = "terraform"
      Project     = "capitalrx-connect"
    }
  }
}

module "lambdas" {
  source             = "../../modules/lambdas"
  environment        = "sandbox"
  aws_region         = var.aws_region
  log_retention_days = var.log_retention_days
}

# Phone numbers disabled in sandbox — shared account number pool unavailable.
# UAT and prod enable this module against their own dedicated accounts.
# module "phone_numbers" {
#   source               = "../../modules/phone-numbers"
#   environment          = "sandbox"
#   connect_instance_arn = module.amazon_connect.instance_arn
# }

module "amazon_connect" {
  source = "../../modules/amazon-connect"

  environment               = "sandbox"
  aws_region                = var.aws_region
  instance_alias            = var.instance_alias
  identity_management_type  = var.identity_management_type
  inbound_calls_enabled     = var.inbound_calls_enabled
  outbound_calls_enabled    = var.outbound_calls_enabled
  contact_lens_enabled      = var.contact_lens_enabled
  contact_flow_logs_enabled = var.contact_flow_logs_enabled

  # Phone numbers null in sandbox — queues will have no outbound caller ID.
  # Populate these from module.phone_numbers outputs in UAT and prod.
  phone_number_id_primary           = null
  phone_number_id_secondary         = null
  phone_number_id_tertiary          = null
  phone_number_id_pharmacy_helpdesk = null
  phone_number_id_commercial        = null

  lambda_arn_tfn_lookup                      = module.lambdas.lambda_arn_tfn_lookup
  lambda_arn_connect_routing                 = module.lambdas.lambda_arn_connect_routing
  lambda_arn_get_call_details                = module.lambdas.lambda_arn_get_call_details
  lambda_arn_get_control_data                = module.lambdas.lambda_arn_get_control_data
  lambda_arn_sf_invoke_api                   = module.lambdas.lambda_arn_sf_invoke_api
  lambda_arn_stripe_create_cardpaymentintent = module.lambdas.lambda_arn_stripe_create_cardpaymentintent
  lambda_arn_stripe_create_cardtoken         = module.lambdas.lambda_arn_stripe_create_cardtoken
  lambda_arn_validate_expirationdate         = module.lambdas.lambda_arn_validate_expirationdate
  lambda_arn_state_lookup                    = module.lambdas.lambda_arn_state_lookup
}
