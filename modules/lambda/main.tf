# ── archive_file: zip each function source at plan time ──────────────────────
data "archive_file" "tfn_lookup" {
  type        = "zip"
  source_dir  = "${path.module}/functions/TFN_Lookup"
  output_path = "${path.module}/.builds/TFN_Lookup.zip"
}

data "archive_file" "connect_routing" {
  type        = "zip"
  source_dir  = "${path.module}/functions/connect-routing"
  output_path = "${path.module}/.builds/connect-routing.zip"
}

data "archive_file" "get_control_data" {
  type        = "zip"
  source_dir  = "${path.module}/functions/get-control-data"
  output_path = "${path.module}/.builds/get-control-data.zip"
}

data "archive_file" "get_call_data" {
  type        = "zip"
  source_dir  = "${path.module}/functions/get-call-data"
  output_path = "${path.module}/.builds/get-call-data.zip"
}

# ── IAM execution roles ───────────────────────────────────────────────────────
resource "aws_iam_role" "lambda_exec" {
  for_each = local.functions

  name = "capitalrx-${var.environment}-${each.key}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })

  tags = { Name = "capitalrx-${var.environment}-${each.key}-lambda-role" }
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  for_each = local.functions

  role       = aws_iam_role.lambda_exec[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# ── DynamoDB read policy for TFN_Lookup ───────────────────────────────────────
resource "aws_iam_role_policy" "tfn_lookup_dynamodb" {
  name = "capitalrx-${var.environment}-tfn-lookup-dynamodb"
  role = aws_iam_role.lambda_exec["tfn_lookup"].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["dynamodb:GetItem", "dynamodb:Query", "dynamodb:Scan"]
      Resource = var.tfn_inventory_table_arn
    }]
  })
}

# ── Connect read policy for TFN_Lookup (instance discovery at runtime) ────────
# TFN_Lookup discovers its Connect instance via connect:ListInstances at runtime
# using the ENVIRONMENT env var — avoids circular Terraform dependency between
# the lambda and connect modules.
resource "aws_iam_role_policy" "tfn_lookup_connect" {
  name = "capitalrx-${var.environment}-tfn-lookup-connect"
  role = aws_iam_role.lambda_exec["tfn_lookup"].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["connect:ListInstances", "connect:DescribeInstance"]
      Resource = "*"
    }]
  })
}

# ── Function definitions ──────────────────────────────────────────────────────
locals {
  functions = {
    tfn_lookup = {
      function_name    = "cap-TFN_Lookup"
      handler          = "lambda_function.lambda_handler"
      runtime          = "python3.12"
      description      = "Phone number lookup against TFN_Inventory DynamoDB table"
      filename         = data.archive_file.tfn_lookup.output_path
      source_code_hash = data.archive_file.tfn_lookup.output_base64sha256
      timeout          = 3
      memory_size      = 128
      environment_vars = {
        ENVIRONMENT         = var.environment
        DYNAMODB_TABLE_NAME = var.tfn_inventory_table_name
      }
    }
    connect_routing = {
      function_name    = "cap-connect-routing"
      handler          = "connect_routing.handler"
      runtime          = "python3.11"
      description      = "Routing decision logic for External IVR flows"
      filename         = data.archive_file.connect_routing.output_path
      source_code_hash = data.archive_file.connect_routing.output_base64sha256
      timeout          = 10
      memory_size      = 128
      environment_vars = {
        ENVIRONMENT = var.environment
      }
    }
    get_control_data = {
      function_name    = "cap-get-control-data"
      handler          = "get_control_data.lambda_handler"
      runtime          = "python3.11"
      description      = "Returns control/configuration data for IVR flows"
      filename         = data.archive_file.get_control_data.output_path
      source_code_hash = data.archive_file.get_control_data.output_base64sha256
      timeout          = 10
      memory_size      = 128
      environment_vars = {
        ENVIRONMENT = var.environment
      }
    }
    get_call_data = {
      function_name    = "cap-get-call-data"
      handler          = "get_call_data.lambda_handler"
      runtime          = "python3.11"
      description      = "Returns call metadata for the External IVR Inbound flow"
      filename         = data.archive_file.get_call_data.output_path
      source_code_hash = data.archive_file.get_call_data.output_base64sha256
      timeout          = 10
      memory_size      = 128
      environment_vars = {
        ENVIRONMENT = var.environment
      }
    }
  }
}

resource "aws_lambda_function" "this" {
  for_each = local.functions

  function_name    = each.value.function_name
  description      = each.value.description
  role             = aws_iam_role.lambda_exec[each.key].arn
  handler          = each.value.handler
  runtime          = each.value.runtime
  timeout          = each.value.timeout
  memory_size      = each.value.memory_size
  filename         = each.value.filename
  source_code_hash = each.value.source_code_hash
  architectures    = ["x86_64"]

  environment {
    variables = each.value.environment_vars
  }

  tags = { Name = each.value.function_name }
}

# ── Connect invoke permissions ────────────────────────────────────────────────
resource "aws_lambda_permission" "allow_connect" {
  for_each = local.functions

  statement_id  = "AllowConnectInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this[each.key].function_name
  principal     = "connect.amazonaws.com"
}

# ── SSM: publish ARNs for observability / cross-module reference ──────────────
resource "aws_ssm_parameter" "lambda_arn" {
  for_each = local.functions

  name  = "/capitalrx/${var.environment}/lambda/${each.value.function_name}/arn"
  type  = "String"
  value = aws_lambda_function.this[each.key].arn
  tags  = { Name = "/capitalrx/${var.environment}/lambda/${each.value.function_name}/arn" }
}
