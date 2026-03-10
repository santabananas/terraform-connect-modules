variable "environment" {
  type = string
}

variable "use_sar" {
  description = "true = deploy sfInvokeAPI via SAR (uat/prod), false = deploy stub Lambda (sandbox/staging)"
  type        = bool
  default     = false
}

variable "salesforce_sar_version" {
  description = "Semantic version of the amazon-connect-salesforce-lambda SAR application"
  type        = string
  default     = "2.19.0"   # Pin to known-good version — update deliberately
}

variable "sf_host" {
  description = "Salesforce instance URL e.g. https://capitalrx.my.salesforce.com/"
  type        = string
}

variable "sf_username" {
  description = "Salesforce API username"
  type        = string
}

variable "sf_version" {
  description = "Salesforce API version e.g. v65.0"
  type        = string
  default     = "v65.0"
}

variable "sf_adapter_namespace" {
  description = "Salesforce adapter namespace"
  type        = string
  default     = "amazonconnect"
}

variable "sf_production" {
  description = "true = production Salesforce org, false = sandbox"
  type        = bool
  default     = false
}

variable "logging_level" {
  description = "Lambda logging level: DEBUG, INFO, WARNING, ERROR"
  type        = string
  default     = "INFO"
}
