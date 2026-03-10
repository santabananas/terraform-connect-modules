environment          = "uat"
aws_region           = "us-east-1"
aws_profile          = "connect-uat"
terraform_user_name  = "REPLACE_WITH_UAT_TERRAFORM_USER"
use_sar              = true   # SAR will be deployed by Terraform in UAT
phone_numbers        = []

# sf_invoke_api_arn not needed when use_sar=true — ARN comes from SAR module output
sf_invoke_api_arn    = ""

# Salesforce UAT org details — replace before deploying
sf_host              = "REPLACE_ME"
sf_username          = "REPLACE_ME"
sf_production        = false
sf_logging_level     = "INFO"

# Service quota increase requests
quota_concurrent_calls = 100
quota_phone_numbers    = 50
quota_users            = 500
quota_contact_flows    = 200
quota_queues           = 100
quota_routing_profiles = 100
