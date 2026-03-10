output "policies_applied" {
  description = "List of IAM policies attached to the Terraform user"
  value = [
    aws_iam_user_policy.sar.name,
    aws_iam_user_policy.secretsmanager.name,
    aws_iam_user_policy.connect.name,
    aws_iam_user_policy.servicequotas.name,
    aws_iam_user_policy.cloudformation.name,
  ]
}
