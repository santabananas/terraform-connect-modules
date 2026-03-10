output "quota_requests" {
  description = "Quota increase requests submitted — only includes quotas where desired > current"
  value = {
    for k, v in aws_servicequotas_service_quota.connect :
    k => {
      quota_code    = v.quota_code
      requested     = v.value
      status        = v.request_status
    }
  }
}

output "current_quotas" {
  description = "Current applied quota values before any increases"
  value = {
    for k, v in data.aws_servicequotas_service_quota.connect :
    k => v.value
  }
}
