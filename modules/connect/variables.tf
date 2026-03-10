variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "aws_profile" {
  description = "AWS CLI profile name — used for phone number flow association"
  type        = string
}

variable "lambda_tfn_lookup" {
  description = "ARN of the TFN_Lookup Lambda function"
  type        = string
}

variable "lambda_sf_invoke_api" {
  description = "ARN of the SAR-deployed sfInvokeAPI Lambda function"
  type        = string
}

variable "lambda_connect_routing" {
  description = "ARN of the connect-routing Lambda function"
  type        = string
}

variable "lambda_get_control_data" {
  description = "ARN of the get-control-data Lambda function"
  type        = string
}

variable "lambda_get_call_data" {
  description = "ARN of the get-call-data Lambda function"
  type        = string
}

variable "kinesis_ctr_stream_arn" {
  description = "ARN of the Kinesis stream for Contact Trace Records"
  type        = string
}

variable "kinesis_agent_stream_arn" {
  description = "ARN of the Kinesis stream for agent events"
  type        = string
}

variable "recordings_bucket_arn" {
  description = "ARN of the S3 bucket for call recordings"
  type        = string
}

variable "recordings_bucket_name" {
  description = "Name of the S3 bucket for call recordings"
  type        = string
}

variable "prompts_bucket_name" {
  description = "Name of the S3 bucket for Connect audio prompts"
  type        = string
}

variable "phone_numbers" {
  description = "Phone numbers to claim and associate to contact flows"
  type = list(object({
    phone_number     = string
    description      = string
    contact_flow_key = string
    country_code     = string
    type             = string
  }))
  default = []
}


variable "connect_view_arn" {
  description = "ARN of the Connect View resource used by the View flow (format: arn:aws:connect:region:account:instance/id/view/id:$LATEST)"
  type        = string
  default     = ""
}
