variable "environment" {
  description = "Environment name — used in naming as capitalrx-(environment)"
  type        = string

  validation {
    condition     = contains(["sandbox", "staging", "uat", "prod"], var.environment)
    error_message = "Must be one of: sandbox, staging, uat, prod."
  }
}

variable "aws_profile" {
  description = "AWS CLI profile name — used for phone number flow association"
  type        = string
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

# ── Phone numbers ─────────────────────────────────────────────────────────────
variable "phone_numbers" {
  description = "Phone numbers to claim. Empty list in sandbox/staging."
  type = list(object({
    phone_number     = string   # E.164 or empty for auto-assign
    description      = string
    contact_flow_key = string   # customer_care | external_ivr
    country_code     = string
    type             = string   # DID | TOLL_FREE
  }))
  default = []
}

# ── Salesforce ────────────────────────────────────────────────────────────────
variable "sf_host" {
  description = "Salesforce instance URL e.g. https://capitalrx.my.salesforce.com/"
  type        = string
}

variable "sf_username" {
  description = "Salesforce API username"
  type        = string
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
