variable "environment" {
  type = string
}

variable "ctr_shard_count" {
  description = "Number of shards for the CTR Kinesis stream"
  type        = number
  default     = 1
}

variable "agent_events_shard_count" {
  description = "Number of shards for the agent events Kinesis stream"
  type        = number
  default     = 1
}
