variable "environment" {
  type = string
}

# ── Quota target values ───────────────────────────────────────────────────────
# Defaults are conservative — override in tfvars for prod-scale environments.
# AWS default limits are shown in comments for reference.

variable "quota_concurrent_calls" {
  description = "Concurrent active voice calls per instance (AWS default: 10)"
  type        = number
  default     = 50
}

variable "quota_phone_numbers" {
  description = "Phone numbers per instance (AWS default: 5)"
  type        = number
  default     = 20
}

variable "quota_users" {
  description = "Users per instance (AWS default: 500)"
  type        = number
  default     = 500
}

variable "quota_contact_flows" {
  description = "Contact flows per instance (AWS default: 100)"
  type        = number
  default     = 200
}

variable "quota_queues" {
  description = "Queues per instance (AWS default: 50)"
  type        = number
  default     = 100
}

variable "quota_routing_profiles" {
  description = "Routing profiles per instance (AWS default: 100)"
  type        = number
  default     = 100
}
