output "instance_id" {
  value = aws_connect_instance.this.id
}

output "instance_arn" {
  value = aws_connect_instance.this.arn
}

output "claimed_phone_numbers" {
  value = { for k, v in aws_connect_phone_number.this : k => v.arn }
}

output "queue_arns" {
  value = {
    member_agent         = aws_connect_queue.member_agent.arn
    member_agent_spanish = aws_connect_queue.member_agent_spanish.arn
    commercial_member    = aws_connect_queue.commercial_member.arn
    medicare_member      = aws_connect_queue.medicare_member.arn
    prescriber           = aws_connect_queue.prescriber.arn
    pharmacy_help_desk   = aws_connect_queue.pharmacy_help_desk.arn
    m3p                  = aws_connect_queue.m3p.arn
    care_advocate        = aws_connect_queue.care_advocate.arn
    basic                = data.aws_connect_queue.basic.arn
  }
}

output "flow_arns" {
  value = {
    customer_care_standard = aws_connect_contact_flow.customer_care_standard.arn
    external_ivr           = aws_connect_contact_flow.external_ivr.arn
    external_ivr_inbound   = aws_connect_contact_flow.external_ivr_inbound.arn
    disconnect             = aws_connect_contact_flow.disconnect.arn
    view                   = aws_connect_contact_flow.view.arn
  }
}
