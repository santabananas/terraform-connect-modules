output "tfn_inventory_table_name" {
  description = "Name of the TFN_Inventory DynamoDB table"
  value       = aws_dynamodb_table.tfn_inventory.name
}

output "tfn_inventory_table_arn" {
  description = "ARN of the TFN_Inventory DynamoDB table"
  value       = aws_dynamodb_table.tfn_inventory.arn
}
