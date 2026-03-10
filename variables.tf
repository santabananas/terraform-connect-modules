variable "sf_invoke_api_arn" {
  description = "ARN of the existing sfInvokeAPI Lambda. Used when SAR is pre-deployed (staging). Leave empty when use_sar=false and stub is deployed by Terraform."
  type        = string
  default     = ""
}

variable "use_sar" {
  description = "Deploy sfInvokeAPI via SAR. Set true only when SAR access is confirmed and SF credentials are ready."
  type        = bool
  default     = false
}

variable "terraform_user_name" {
  description = "IAM username of the Terraform deployment user"
  type        = string
}

variable "aws_profile" {
  description = "AWS CLI profile name — used for phone number flow association"
  type        = string
  default     = "{{ os.environ['CAPITALRX_ENVIRONMENT'] -}}"
}

variable "environment" {
  description = "Environment name — used in naming as capitalrx-(environment)"
  type        = string
  default     = "{{ os.environ['CAPITALRX_ENVIRONMENT'] -}}"

  validation {
    condition     = contains(["sandbox", "stagingcloudhesive", "uat", "prod"], var.environment)
    error_message = "Must be one of: sandbox, stagingcloudhesive, uat, prod."
  }
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

# ── Phone numbers ─────────────────────────────────────────────────────────────
variable "phone_numbers" {
  description = "Phone numbers to claim. Empty list in sandbox/staging."
  type = list(object({
    phone_number     = string
    description      = string
    contact_flow_key = string
    country_code     = string
    type             = string
  }))
  default = []
}

# ── Salesforce ────────────────────────────────────────────────────────────────
variable "sf_host" {
  description = "Salesforce instance URL e.g. https://capitalrx.my.salesforce.com/"
  type        = string
  default     = "https://capitalrx--telephony.sandbox.my.salesforce.com/"
}

variable "sf_username" {
  description = "Salesforce API username"
  type        = string
  default     = "apiuser@capitalrx--telephony.sandbox.my.salesforce.com"
}

variable "sf_version" {
  description = "Salesforce API version"
  type        = string
  default     = "v65.0"
}

variable "sf_adapter_namespace" {
  description = "Salesforce adapter namespace"
  type        = string
  default     = "amazonconnect"
}

variable "sf_production" {
  description = "true for production Salesforce org, false for sandbox"
  type        = bool
  default     = false
}

variable "sf_logging_level" {
  description = "sfInvokeAPI logging level"
  type        = string
  default     = "INFO"
}


variable "connect_view_arn" {
  description = "ARN of the Connect View resource used by the View flow"
  type        = string
  default     = ""
}

# ── Service Quotas ────────────────────────────────────────────────────────────
variable "quota_concurrent_calls" {
  description = "Concurrent active voice calls per instance"
  type        = number
  default     = 50
}

variable "quota_phone_numbers" {
  description = "Phone numbers per instance"
  type        = number
  default     = 20
}

variable "quota_users" {
  description = "Users per instance"
  type        = number
  default     = 500
}

variable "quota_contact_flows" {
  description = "Contact flows per instance"
  type        = number
  default     = 200
}

variable "quota_queues" {
  description = "Queues per instance"
  type        = number
  default     = 100
}

variable "quota_routing_profiles" {
  description = "Routing profiles per instance"
  type        = number
  default     = 100
}
