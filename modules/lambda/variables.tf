variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "tfn_inventory_table_name" {
  description = "Name of the TFN_Inventory DynamoDB table"
  type        = string
}

variable "tfn_inventory_table_arn" {
  description = "ARN of the TFN_Inventory DynamoDB table"
  type        = string
}
