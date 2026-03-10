environment          = "prod"
aws_region           = "us-east-1"
aws_profile          = "connect-prod"
terraform_user_name  = "REPLACE_WITH_PROD_TERRAFORM_USER"
use_sar              = true   # SAR will be deployed by Terraform in prod
phone_numbers        = []

# sf_invoke_api_arn not needed when use_sar=true — ARN comes from SAR module output
sf_invoke_api_arn    = ""

# Salesforce prod org details — replace before deploying
sf_host              = "REPLACE_ME"
sf_username          = "REPLACE_ME"
sf_production        = true
sf_logging_level     = "WARN"

# Service quota increase requests — review and adjust before deploying
quota_concurrent_calls = 1300
quota_phone_numbers    = 600
quota_users            = 1000
quota_contact_flows    = 300
quota_queues           = 200
quota_routing_profiles = 200
