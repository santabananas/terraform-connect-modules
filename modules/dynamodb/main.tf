# ── TFN_Inventory Table ───────────────────────────────────────────────────────
# Stores phone number (TFN) to account metadata mappings.
# Read by TFN_Lookup Lambda on every inbound call.
resource "aws_dynamodb_table" "tfn_inventory" {
  name         = "TFN_Inventory"
  billing_mode = "PAY_PER_REQUEST"   # Auto-scales, no capacity planning needed
  hash_key     = "tfn"               # Partition key — E.164 phone number

  attribute {
    name = "tfn"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Name        = "TFN_Inventory"
    Environment = var.environment
  }
}
