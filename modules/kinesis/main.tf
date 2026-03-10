# ── Kinesis: Contact Trace Records ───────────────────────────────────────────
resource "aws_kinesis_stream" "ctr" {
  name             = "capitalrx-${var.environment}-connect-ctr"
  shard_count      = var.ctr_shard_count
  retention_period = 24

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  tags = { Name = "capitalrx-${var.environment}-connect-ctr" }
}

# ── Kinesis: Agent Events ─────────────────────────────────────────────────────
resource "aws_kinesis_stream" "agent_events" {
  name             = "capitalrx-${var.environment}-connect-agent-events"
  shard_count      = var.agent_events_shard_count
  retention_period = 24

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  tags = { Name = "capitalrx-${var.environment}-connect-agent-events" }
}
