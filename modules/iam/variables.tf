variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "terraform_user_name" {
  description = "IAM username of the Terraform deployment user"
  type        = string
}
