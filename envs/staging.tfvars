environment  = "stagingcloudhesive"
aws_region   = "us-east-1"
aws_profile  = "{{ os.environ['CAPITALRX_ENVIRONMENT'] -}}"
use_sar      = false
phone_numbers = []

# sfInvokeAPI is pre-deployed in staging via SAR — provide the existing ARN here
# Find it with: aws lambda get-function --function-name <name> --query Configuration.FunctionArn
sf_invoke_api_arn = "arn:aws:lambda:us-east-1:164801376595:function:serverlessrepo-AmazonConnectSalesforce-sfInvokeAPI-a3N77tfJckKF"

# terraform_user_name — set to the IAM user running the deployment in staging
terraform_user_name = "REPLACE_WITH_STAGING_TERRAFORM_USER"

# SF defaults are set in variables.tf — override here only if different
# sf_host     = "https://capitalrx--telephony.sandbox.my.salesforce.com/"
# sf_username = "apiuser@capitalrx--telephony.sandbox.my.salesforce.com"


# Connect View ARN for View flow
connect_view_arn = "arn:aws:connect:us-east-1:164801376595:instance/9e98e337-4808-4b20-bb8b-38a31dfbaf24/view/f3ad1571-8cf6-442f-a38e-14f5e15e4153:$LATEST"

# Service quota increase requests
quota_concurrent_calls = 50
quota_phone_numbers    = 20
quota_users            = 500
quota_contact_flows    = 200
quota_queues           = 100
quota_routing_profiles = 100
