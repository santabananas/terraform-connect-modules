# ── IAM policies required by the Terraform deployment user ───────────────────
# These supplement whatever base permissions the Terraform user already has.
# Attach additional policies here as new AWS services are added to the template.

# ── Serverless Application Repository ────────────────────────────────────────
resource "aws_iam_user_policy" "sar" {
  name = "capitalrx-${var.environment}-terraform-sar"
  user = var.terraform_user_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "serverlessrepo:CreateCloudFormationChangeSet",
          "serverlessrepo:GetApplication",
          "serverlessrepo:GetCloudFormationTemplate",
          "serverlessrepo:ListApplicationVersions",
          "serverlessrepo:ListApplications"
        ]
        Resource = "arn:aws:serverlessrepo:us-east-1:368898117003:applications/amazon-connect-salesforce-lambda"
      }
    ]
  })
}

# ── Secrets Manager ───────────────────────────────────────────────────────────
resource "aws_iam_user_policy" "secretsmanager" {
  name = "capitalrx-${var.environment}-terraform-secretsmanager"
  user = var.terraform_user_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:CreateSecret",
          "secretsmanager:DeleteSecret",
          "secretsmanager:DescribeSecret",
          "secretsmanager:GetSecretValue",
          "secretsmanager:PutSecretValue",
          "secretsmanager:TagResource",
          "secretsmanager:UntagResource",
          "secretsmanager:UpdateSecret",
          "secretsmanager:RestoreSecret"
        ]
        Resource = "arn:aws:secretsmanager:${var.aws_region}:*:secret:capitalrx/${var.environment}/*"
      }
    ]
  })
}

# ── Connect ───────────────────────────────────────────────────────────────────
resource "aws_iam_user_policy" "connect" {
  name = "capitalrx-${var.environment}-terraform-connect"
  user = var.terraform_user_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["connect:*"]
        Resource = "*"
      }
    ]
  })
}

# ── Service Quotas ────────────────────────────────────────────────────────────
resource "aws_iam_user_policy" "servicequotas" {
  name = "capitalrx-${var.environment}-terraform-servicequotas"
  user = var.terraform_user_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "servicequotas:GetServiceQuota",
          "servicequotas:GetAWSDefaultServiceQuota",
          "servicequotas:RequestServiceQuotaIncrease",
          "servicequotas:ListRequestedServiceQuotaChanges",
          "servicequotas:ListServiceQuotas",
          "servicequotas:ListServices"
        ]
        Resource = "*"
      }
    ]
  })
}
resource "aws_iam_user_policy" "cloudformation" {
  name = "capitalrx-${var.environment}-terraform-cloudformation"
  user = var.terraform_user_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudformation:CreateStack",
          "cloudformation:UpdateStack",
          "cloudformation:DeleteStack",
          "cloudformation:DescribeStacks",
          "cloudformation:DescribeStackEvents",
          "cloudformation:DescribeStackResource",
          "cloudformation:DescribeStackResources",
          "cloudformation:GetTemplate",
          "cloudformation:ListStackResources",
          "cloudformation:CreateChangeSet",
          "cloudformation:ExecuteChangeSet",
          "cloudformation:DescribeChangeSet",
          "cloudformation:DeleteChangeSet"
        ]
        Resource = "*"
      }
    ]
  })
}
