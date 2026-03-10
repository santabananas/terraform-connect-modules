output "connect_instance_id" {
  value = module.connect.instance_id
}

output "connect_instance_arn" {
  value = module.connect.instance_arn
}

output "lambda_arns" {
  value = merge(
    module.lambda.function_arns,
    { "sfInvokeAPI" = local.sf_invoke_api_arn }
  )
}


output "tfn_inventory_table_name" {
  value = module.dynamodb.tfn_inventory_table_name
}

output "kinesis_ctr_stream_arn" {
  value = module.kinesis.ctr_stream_arn
}

output "recordings_bucket_name" {
  value = module.s3.recordings_bucket_name
}

output "prompts_bucket_name" {
  value = module.s3.prompts_bucket_name
}

output "claimed_phone_numbers" {
  value = module.connect.claimed_phone_numbers
}

output "quota_requests" {
  description = "Service quota increase requests submitted this deployment"
  value       = module.quotas.quota_requests
}

output "current_quotas" {
  description = "Connect quota values at time of deployment"
  value       = module.quotas.current_quotas
}
