output "ctr_stream_arn" {
  value = aws_kinesis_stream.ctr.arn
}

output "ctr_stream_name" {
  value = aws_kinesis_stream.ctr.name
}

output "agent_stream_arn" {
  value = aws_kinesis_stream.agent_events.arn
}

output "agent_stream_name" {
  value = aws_kinesis_stream.agent_events.name
}
