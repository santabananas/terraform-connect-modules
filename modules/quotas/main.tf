# ── Amazon Connect Service Quota Increase Requests ────────────────────────────
# Submits increase requests for key Connect quotas after the instance is created.
# NOTE: Requests are not synchronous — AWS may take 24-48hrs to approve some.
#       This resource will show as "pending" in the AWS console until approved.
#       Re-running apply after approval will not re-submit the request.

locals {
  quotas = {
    concurrent_calls = {
      quota_code     = "L-E4F29C77"
      quota_name     = "Concurrent active voice calls per instance"
      desired_value  = var.quota_concurrent_calls
    }
    phone_numbers = {
      quota_code     = "L-1BED5F60"
      quota_name     = "Phone numbers per instance"
      desired_value  = var.quota_phone_numbers
    }
    users = {
      quota_code     = "L-9B198FD4"
      quota_name     = "Users per instance"
      desired_value  = var.quota_users
    }
    contact_flows = {
      quota_code     = "L-C5394D8B"
      quota_name     = "Contact flows per instance"
      desired_value  = var.quota_contact_flows
    }
    queues = {
      quota_code     = "L-D6D9D447"
      quota_name     = "Queues per instance"
      desired_value  = var.quota_queues
    }
    routing_profiles = {
      quota_code     = "L-0A8F5E9A"
      quota_name     = "Routing profiles per instance"
      desired_value  = var.quota_routing_profiles
    }
  }
}

data "aws_servicequotas_service_quota" "connect" {
  for_each     = local.quotas
  service_code = "connect"
  quota_code   = each.value.quota_code
}

resource "aws_servicequotas_service_quota" "connect" {
  for_each = {
    for k, v in local.quotas :
    k => v
    # Only request an increase if desired value exceeds current applied quota
    if v.desired_value > data.aws_servicequotas_service_quota.connect[k].value
  }

  service_code = "connect"
  quota_code   = each.value.quota_code
  value        = each.value.desired_value
}
