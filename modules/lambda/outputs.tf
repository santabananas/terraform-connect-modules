output "tfn_lookup_arn" {
  value = aws_lambda_function.this["tfn_lookup"].arn
}

output "connect_routing_arn" {
  value = aws_lambda_function.this["connect_routing"].arn
}

output "get_control_data_arn" {
  value = aws_lambda_function.this["get_control_data"].arn
}

output "get_call_data_arn" {
  value = aws_lambda_function.this["get_call_data"].arn
}

output "function_arns" {
  description = "Map of all Lambda function names to ARNs"
  value = {
    for k, v in aws_lambda_function.this : local.functions[k].function_name => v.arn
  }
}
