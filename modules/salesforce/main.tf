# ── Salesforce Credentials Secret ─────────────────────────────────────────────
resource "aws_secretsmanager_secret" "salesforce" {
  name        = "capitalrx/${var.environment}/salesforce/credentials"
  description = "Salesforce API credentials for capitalrx-${var.environment} Connect integration"

  recovery_window_in_days = var.environment == "prod" ? 30 : 7

  tags = { Name = "capitalrx/${var.environment}/salesforce/credentials" }
}

resource "aws_secretsmanager_secret_version" "salesforce_placeholder" {
  secret_id = aws_secretsmanager_secret.salesforce.id

  secret_string = jsonencode({
    username       = "REPLACE_ME"
    password       = "REPLACE_ME"
    security_token = "REPLACE_ME"
    client_id      = "REPLACE_ME"
    client_secret  = "REPLACE_ME"
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

# ── sfInvokeAPI Lambda ────────────────────────────────────────────────────────
# In sandbox/staging: deployed as a stub Lambda from local source code.
# In UAT/prod: set use_sar = true in tfvars to deploy via AWS Serverless
# Application Repository once SAR access and Salesforce credentials are ready.

locals {
  use_sar = var.use_sar
}

# ── Stub Lambda (sandbox/staging) ────────────────────────────────────────────
data "archive_file" "sf_invoke_api" {
  count       = local.use_sar ? 0 : 1
  type        = "zip"
  source_dir  = "${path.module}/../../modules/lambda/functions/sfInvokeAPI"
  output_path = "${path.module}/.builds/sfInvokeAPI.zip"
}

resource "aws_iam_role" "sf_invoke_api" {
  count = local.use_sar ? 0 : 1
  name  = "capitalrx-${var.environment}-sfInvokeAPI-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })

  tags = { Name = "capitalrx-${var.environment}-sfInvokeAPI-lambda-role" }
}

resource "aws_iam_role_policy_attachment" "sf_invoke_api_basic" {
  count      = local.use_sar ? 0 : 1
  role       = aws_iam_role.sf_invoke_api[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "sf_invoke_api_stub" {
  count         = local.use_sar ? 0 : 1
  function_name = "cap-sfInvokeAPI"
  description   = "Salesforce API bridge — stub for ${var.environment}"
  role          = aws_iam_role.sf_invoke_api[0].arn
  handler       = "sfInvokeAPI.lambda_handler"
  runtime       = "python3.10"
  timeout       = 6
  memory_size   = 128
  filename      = data.archive_file.sf_invoke_api[0].output_path
  source_code_hash = data.archive_file.sf_invoke_api[0].output_base64sha256
  architectures = ["x86_64"]

  environment {
    variables = {
      ENVIRONMENT  = var.environment
      SF_HOST      = var.sf_host
      SF_USERNAME  = var.sf_username
      SF_VERSION   = var.sf_version
      SF_ADAPTER_NAMESPACE = var.sf_adapter_namespace
      SF_PRODUCTION        = tostring(var.sf_production)
      LOGGING_LEVEL        = var.logging_level
      SF_CREDENTIALS_SECRETS_MANAGER_ARN = aws_secretsmanager_secret.salesforce.arn
    }
  }

  tags = { Name = "sfInvokeAPI" }
}

resource "aws_lambda_permission" "allow_connect_stub" {
  count         = local.use_sar ? 0 : 1
  statement_id  = "AllowConnectInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.sf_invoke_api_stub[0].function_name
  principal     = "connect.amazonaws.com"
}

# ── SAR Deployment (uat/prod) ─────────────────────────────────────────────────
resource "aws_serverlessapplicationrepository_cloudformation_stack" "salesforce" {
  count            = local.use_sar ? 1 : 0
  name             = "capitalrx-${var.environment}-connect-salesforce"
  application_id   = "arn:aws:serverlessrepo:us-east-1:368898117003:applications/amazon-connect-salesforce-lambda"
  semantic_version = var.salesforce_sar_version
  capabilities     = ["CAPABILITY_IAM", "CAPABILITY_NAMED_IAM", "CAPABILITY_AUTO_EXPAND"]

  parameters = {
    sfHost                         = var.sf_host
    sfUsername                     = var.sf_username
    sfVersion                      = var.sf_version
    sfAdapterNamespace             = var.sf_adapter_namespace
    sfProduction                   = tostring(var.sf_production)
    sfCredentialsSecretsManagerARN = aws_secretsmanager_secret.salesforce.arn
    loggingLevel                   = var.logging_level
  }

  tags = { Name = "capitalrx-${var.environment}-connect-salesforce" }
}

data "aws_cloudformation_stack" "salesforce" {
  count = local.use_sar ? 1 : 0
  name  = aws_serverlessapplicationrepository_cloudformation_stack.salesforce[0].id
}

resource "aws_lambda_permission" "allow_connect_sf" {
  count         = local.use_sar ? 1 : 0
  statement_id  = "AllowConnectInvoke"
  action        = "lambda:InvokeFunction"
  function_name = data.aws_cloudformation_stack.salesforce[0].outputs["sfInvokeAPIArn"]
  principal     = "connect.amazonaws.com"
}

# ── SSM: publish sfInvokeAPI ARN ──────────────────────────────────────────────
resource "aws_ssm_parameter" "sf_invoke_api_arn" {
  name  = "/capitalrx/${var.environment}/lambda/sfInvokeAPI/arn"
  type  = "String"
  value = local.use_sar ? data.aws_cloudformation_stack.salesforce[0].outputs["sfInvokeAPIArn"] : aws_lambda_function.sf_invoke_api_stub[0].arn
  tags  = { Name = "/capitalrx/${var.environment}/lambda/sfInvokeAPI/arn" }
}
