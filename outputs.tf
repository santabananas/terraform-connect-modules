output "connect_instance_id" {
  value = module.connect.instance_id
}

output "connect_instance_arn" {
  value = module.connect.instance_arn
}

output "lambda_arns" {
  value = merge(
    module.lambda.function_arns,
    { "sfInvokeAPI" = module.salesforce.sf_invoke_api_arn }
  )
}

output "sf_credentials_secret_arn" {
  description = "Populate this secret manually with Salesforce credentials post-deploy"
  value       = module.salesforce.sf_credentials_secret_arn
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
