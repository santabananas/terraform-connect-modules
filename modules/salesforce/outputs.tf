output "sf_invoke_api_arn" {
  description = "ARN of the sfInvokeAPI Lambda function"
  value       = var.use_sar ? data.aws_cloudformation_stack.salesforce[0].outputs["sfInvokeAPIArn"] : aws_lambda_function.sf_invoke_api_stub[0].arn
}

output "sf_credentials_secret_arn" {
  description = "ARN of the Salesforce credentials Secrets Manager secret"
  value       = aws_secretsmanager_secret.salesforce.arn
}
