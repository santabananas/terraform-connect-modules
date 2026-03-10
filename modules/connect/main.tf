# ── Connect Instance ──────────────────────────────────────────────────────────
resource "aws_connect_instance" "this" {
  instance_alias                   = "capitalrx-${var.environment}"
  identity_management_type         = "CONNECT_MANAGED"
  inbound_calls_enabled            = true
  outbound_calls_enabled           = true
  contact_flow_logs_enabled        = true
  contact_lens_enabled             = true
  auto_resolve_best_voices_enabled = true
  multi_party_conference_enabled   = false

  tags = { Name = "capitalrx-${var.environment}" }
}

# ── Data: BasicQueue (auto-created with every instance) ──────────────────────
data "aws_connect_queue" "basic" {
  instance_id = aws_connect_instance.this.id
  name        = "BasicQueue"
}

# ── Hours of Operation ────────────────────────────────────────────────────────
resource "aws_connect_hours_of_operation" "business" {
  instance_id = aws_connect_instance.this.id
  name        = "Business HOO"
  description = "Standard business hours for capitalrx-${var.environment}"
  time_zone   = "America/Chicago"

  config {
    day = "MONDAY"
    start_time {
      hours   = 8
      minutes = 0
    }
    end_time {
      hours   = 17
      minutes = 0
    }
  }
  config {
    day = "TUESDAY"
    start_time {
      hours   = 8
      minutes = 0
    }
    end_time {
      hours   = 17
      minutes = 0
    }
  }
  config {
    day = "WEDNESDAY"
    start_time {
      hours   = 8
      minutes = 0
    }
    end_time {
      hours   = 17
      minutes = 0
    }
  }
  config {
    day = "THURSDAY"
    start_time {
      hours   = 8
      minutes = 0
    }
    end_time {
      hours   = 17
      minutes = 0
    }
  }
  config {
    day = "FRIDAY"
    start_time {
      hours   = 8
      minutes = 0
    }
    end_time {
      hours   = 17
      minutes = 0
    }
  }

  tags = { Name = "Business HOO" }
}

# ── Queues ────────────────────────────────────────────────────────────────────
resource "aws_connect_queue" "member_agent" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRX-Member Agent"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRX Member Agent queue"
  max_contacts          = 0
  tags                  = { Name = "CapRX-Member Agent" }
}

resource "aws_connect_queue" "member_agent_spanish" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRX-Member Agent Spanish"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRX Member Agent Spanish queue"
  max_contacts          = 0
  tags                  = { Name = "CapRX-Member Agent Spanish" }
}

resource "aws_connect_queue" "commercial_member" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRX-Commercial Member"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRX Commercial Member queue"
  max_contacts          = 0
  tags                  = { Name = "CapRX-Commercial Member" }
}

resource "aws_connect_queue" "medicare_member" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRx-Medicare Member"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRx Medicare Member queue"
  max_contacts          = 0
  tags                  = { Name = "CapRx-Medicare Member" }
}

resource "aws_connect_queue" "prescriber" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRX-Prescriber"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRX Prescriber queue"
  max_contacts          = 0
  tags                  = { Name = "CapRX-Prescriber" }
}

resource "aws_connect_queue" "pharmacy_help_desk" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRX-Pharmacy Help Desk"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRX Pharmacy Help Desk queue"
  max_contacts          = 0
  tags                  = { Name = "CapRX-Pharmacy Help Desk" }
}

resource "aws_connect_queue" "m3p" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CapRX-M3P"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CapRX M3P queue"
  max_contacts          = 0
  tags                  = { Name = "CapRX-M3P" }
}

resource "aws_connect_queue" "care_advocate" {
  instance_id           = aws_connect_instance.this.id
  name                  = "CAPRX-Care Advocate"
  hours_of_operation_id = aws_connect_hours_of_operation.business.hours_of_operation_id
  description           = "CAPRX Care Advocate queue"
  max_contacts          = 0
  tags                  = { Name = "CAPRX-Care Advocate" }
}

# ── Routing Profile ───────────────────────────────────────────────────────────
resource "aws_connect_routing_profile" "member_agent" {
  instance_id               = aws_connect_instance.this.id
  name                      = "Member Agent"
  description               = "Routing profile for Member Agent queues"
  default_outbound_queue_id = aws_connect_queue.member_agent.queue_id

  media_concurrencies {
    channel     = "VOICE"
    concurrency = 1
  }

  queue_configs {
    queue_id = aws_connect_queue.member_agent.queue_id
    priority = 1
    delay    = 0
    channel  = "VOICE"
  }
  queue_configs {
    queue_id = aws_connect_queue.member_agent_spanish.queue_id
    priority = 2
    delay    = 0
    channel  = "VOICE"
  }
  queue_configs {
    queue_id = aws_connect_queue.medicare_member.queue_id
    priority = 3
    delay    = 0
    channel  = "VOICE"
  }
  queue_configs {
    queue_id = aws_connect_queue.commercial_member.queue_id
    priority = 4
    delay    = 0
    channel  = "VOICE"
  }

  tags = { Name = "Member Agent" }
}

# ── Lambda Associations ───────────────────────────────────────────────────────
resource "aws_connect_lambda_function_association" "tfn_lookup" {
  instance_id  = aws_connect_instance.this.id
  function_arn = var.lambda_tfn_lookup
}

resource "aws_connect_lambda_function_association" "sf_invoke_api" {
  instance_id  = aws_connect_instance.this.id
  function_arn = var.lambda_sf_invoke_api
}

resource "aws_connect_lambda_function_association" "connect_routing" {
  instance_id  = aws_connect_instance.this.id
  function_arn = var.lambda_connect_routing
}

resource "aws_connect_lambda_function_association" "get_control_data" {
  instance_id  = aws_connect_instance.this.id
  function_arn = var.lambda_get_control_data
}

resource "aws_connect_lambda_function_association" "get_call_data" {
  instance_id  = aws_connect_instance.this.id
  function_arn = var.lambda_get_call_data
}

# ── Instance Storage Configs ──────────────────────────────────────────────────
resource "aws_connect_instance_storage_config" "recordings" {
  instance_id   = aws_connect_instance.this.id
  resource_type = "CALL_RECORDINGS"

  storage_config {
    s3_config {
      bucket_name   = var.recordings_bucket_name
      bucket_prefix = "connect-recordings"
    }
    storage_type = "S3"
  }
}

resource "aws_connect_instance_storage_config" "ctr" {
  instance_id   = aws_connect_instance.this.id
  resource_type = "CONTACT_TRACE_RECORDS"

  storage_config {
    kinesis_stream_config { stream_arn = var.kinesis_ctr_stream_arn }
    storage_type = "KINESIS_STREAM"
  }
}

resource "aws_connect_instance_storage_config" "agent_events" {
  instance_id   = aws_connect_instance.this.id
  resource_type = "AGENT_EVENTS"

  storage_config {
    kinesis_stream_config { stream_arn = var.kinesis_agent_stream_arn }
    storage_type = "KINESIS_STREAM"
  }
}
