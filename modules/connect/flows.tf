# ── Local: base vars used by ALL flows including disconnect and view ───────────
# Does NOT include flow ARNs — those would create a cycle since disconnect
# and view must exist before their ARNs are known.
locals {
  instance_id  = aws_connect_instance.this.id
  instance_arn = aws_connect_instance.this.arn

  base_template_vars = {
    lambda_tfn_lookup            = var.lambda_tfn_lookup
    lambda_sf_invoke_api         = var.lambda_sf_invoke_api
    sf_invoke_api_function_name  = reverse(split(":", var.lambda_sf_invoke_api))[0]
    connect_view_arn             = var.connect_view_arn
    lambda_connect_routing       = var.lambda_connect_routing
    lambda_get_control_data      = var.lambda_get_control_data
    lambda_get_call_data         = var.lambda_get_call_data

    queue_arn_basic                = data.aws_connect_queue.basic.arn
    queue_arn_member_agent         = aws_connect_queue.member_agent.arn
    queue_arn_member_agent_spanish = aws_connect_queue.member_agent_spanish.arn
    queue_arn_prescriber           = aws_connect_queue.prescriber.arn
    queue_arn_pharmacy_help_desk   = aws_connect_queue.pharmacy_help_desk.arn

    module_id_caller_auth_member     = aws_connect_contact_flow_module.caller_auth_member.contact_flow_module_id
    module_id_caller_auth_prescriber = aws_connect_contact_flow_module.caller_auth_prescriber.contact_flow_module_id
  }
}

# ── Local: extended vars for primary flows that reference disconnect + view ────
# Only used AFTER disconnect and view flows have been created.
locals {
  primary_template_vars = merge(local.base_template_vars, {
    flow_arn_disconnect = aws_connect_contact_flow.disconnect.arn
    flow_arn_view       = aws_connect_contact_flow.view.arn
  })
}

# ── Flow Modules ──────────────────────────────────────────────────────────────
resource "aws_connect_contact_flow_module" "caller_auth_member" {
  instance_id = local.instance_id
  name        = "Caller Auth Member"
  description = "Member caller authentication module"
  content     = file("${path.module}/templates/module-caller-auth-member.json.tftpl")
  tags        = { Name = "Caller Auth Member" }
}

resource "aws_connect_contact_flow_module" "caller_auth_prescriber" {
  instance_id = local.instance_id
  name        = "Caller Auth Prescriber/Pharmacy"
  description = "Prescriber and Pharmacy caller authentication module"
  content     = file("${path.module}/templates/module-caller-auth-prescriber.json.tftpl")
  tags        = { Name = "Caller Auth Prescriber/Pharmacy" }
}

# ── Referenced Flows ──────────────────────────────────────────────────────────
resource "aws_connect_contact_flow" "disconnect" {
  instance_id = local.instance_id
  name        = "Sample disconnect flow"
  type        = "CONTACT_FLOW"
  description = "Standard disconnect flow"
  content     = templatefile("${path.module}/templates/disconnect-flow.json.tftpl", local.base_template_vars)
  tags        = { Name = "Sample disconnect flow" }

  depends_on = [
    aws_connect_contact_flow_module.caller_auth_member,
    aws_connect_contact_flow_module.caller_auth_prescriber,
  ]
}

resource "aws_connect_contact_flow" "view" {
  instance_id = local.instance_id
  name        = "View"
  type        = "CONTACT_FLOW"
  description = "View flow used by External IVR flows"
  content     = templatefile("${path.module}/templates/view-flow.json.tftpl", local.base_template_vars)
  tags        = { Name = "View" }
}

# ── Primary Flows ─────────────────────────────────────────────────────────────
resource "aws_connect_contact_flow" "customer_care_standard" {
  instance_id = local.instance_id
  name        = ".Customer Care Standard Call Flow"
  type        = "CONTACT_FLOW"
  description = "Primary inbound contact flow for Customer Care"
  content     = templatefile("${path.module}/templates/customer-care-standard.json.tftpl", local.primary_template_vars)
  tags        = { Name = ".Customer Care Standard Call Flow" }

  depends_on = [
    aws_connect_contact_flow.disconnect,
    aws_connect_contact_flow_module.caller_auth_member,
    aws_connect_contact_flow_module.caller_auth_prescriber,
    aws_connect_lambda_function_association.tfn_lookup,
    aws_connect_lambda_function_association.sf_invoke_api,
  ]
}

resource "aws_connect_contact_flow" "external_ivr" {
  instance_id = local.instance_id
  name        = "Sample External IVR Integration"
  type        = "CONTACT_FLOW"
  description = "External IVR integration"
  content     = templatefile("${path.module}/templates/external-ivr.json.tftpl", local.primary_template_vars)
  tags        = { Name = "Sample External IVR Integration" }

  depends_on = [
    aws_connect_contact_flow.view,
    aws_connect_lambda_function_association.connect_routing,
    aws_connect_lambda_function_association.get_control_data,
  ]
}

resource "aws_connect_contact_flow" "external_ivr_inbound" {
  instance_id = local.instance_id
  name        = "Sample External IVR Integration Inbound"
  type        = "CONTACT_FLOW"
  description = "External IVR integration - inbound entry point"
  content     = templatefile("${path.module}/templates/external-ivr-inbound.json.tftpl", local.primary_template_vars)
  tags        = { Name = "Sample External IVR Integration Inbound" }

  depends_on = [
    aws_connect_contact_flow.view,
    aws_connect_lambda_function_association.get_call_data,
  ]
}

# ── Phone Numbers ─────────────────────────────────────────────────────────────
locals {
  flow_arn_map = {
    customer_care        = aws_connect_contact_flow.customer_care_standard.arn
    external_ivr         = aws_connect_contact_flow.external_ivr.arn
    external_ivr_inbound = aws_connect_contact_flow.external_ivr_inbound.arn
  }
}

resource "aws_connect_phone_number" "this" {
  for_each = { for pn in var.phone_numbers : pn.description => pn }

  target_arn   = local.instance_arn
  country_code = each.value.country_code
  type         = each.value.type
  description  = each.value.description
  tags         = { Name = each.value.description }
}

# ── Phone number → contact flow association ───────────────────────────────────
# aws_connect_phone_number has no contact_flow_id argument and there is no
# separate association resource in the AWS provider. Association is done via
# AWS CLI using a null_resource local-exec provisioner.
resource "null_resource" "phone_number_association" {
  for_each = { for pn in var.phone_numbers : pn.description => pn }

  triggers = {
    phone_number_id = aws_connect_phone_number.this[each.key].phone_number_id
    contact_flow_id = local.flow_arn_map[each.value.contact_flow_key]
  }

  provisioner "local-exec" {
    command = <<-EOT
      aws connect associate-phone-number-contact-flow \
        --phone-number-id ${aws_connect_phone_number.this[each.key].phone_number_id} \
        --instance-id ${local.instance_id} \
        --contact-flow-id ${local.flow_arn_map[each.value.contact_flow_key]} \
        --region ${var.aws_region} \
        --profile ${var.aws_profile}
    EOT
  }

  depends_on = [
    aws_connect_phone_number.this,
    aws_connect_contact_flow.customer_care_standard,
    aws_connect_contact_flow.external_ivr,
    aws_connect_contact_flow.external_ivr_inbound,
  ]
}
