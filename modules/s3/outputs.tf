output "recordings_bucket_name" {
  value = aws_s3_bucket.recordings.id
}

output "recordings_bucket_arn" {
  value = aws_s3_bucket.recordings.arn
}

output "prompts_bucket_name" {
  value = aws_s3_bucket.prompts.id
}

output "prompts_bucket_arn" {
  value = aws_s3_bucket.prompts.arn
}
