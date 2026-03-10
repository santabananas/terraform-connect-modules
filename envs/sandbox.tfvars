environment          = "sandbox"
aws_region           = "us-east-1"
aws_profile          = "connect-sandbox"
terraform_user_name  = "cc-Terraform-user"
use_sar              = false
phone_numbers        = []
sf_host              = "https://capitalrx--telephony.sandbox.my.salesforce.com/"
sf_username          = "apiuser@capitalrx--telephony.sandbox.my.salesforce.com"
sf_production        = false
sf_logging_level     = "DEBUG"

# Service quota increase requests
quota_concurrent_calls = 20
quota_phone_numbers    = 10
quota_users            = 100
quota_contact_flows    = 100
quota_queues           = 50
quota_routing_profiles = 50
