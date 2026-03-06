# CapitalRx Connect Infrastructure

Terraform template for deploying AWS Connect + Lambda across all environments.
Runs against a **completely clean AWS account** — no manual prerequisites.

## Environments

| Environment | Account | Phone Numbers | Instance Name |
|---|---|---|---|
| sandbox | separate | none | capitalrx-sandbox |
| staging | separate | none | capitalrx-staging |
| uat | separate | 1 | capitalrx-uat |
| prod | separate | multiple | capitalrx-prod |

## Directory Structure

```
infra/
├── main.tf                              # Root — wires all modules, sets dependency order
├── variables.tf                         # Root inputs (environment, region, phone_numbers)
├── outputs.tf                           # Root outputs
├── envs/
│   ├── sandbox.tfvars                   # Sandbox values (no phone numbers)
│   ├── staging.tfvars                   # Staging values (no phone numbers)
│   ├── uat.tfvars                       # UAT values (1 phone number)
│   ├── prod.tfvars                      # Prod values (multiple phone numbers)
│   ├── backend-sandbox.hcl             # Remote state config for sandbox
│   ├── backend-staging.hcl             # Remote state config for staging
│   ├── backend-uat.hcl                 # Remote state config for UAT
│   └── backend-prod.hcl                # Remote state config for prod
└── modules/
    ├── connect/                         # Instance, hours, queues, routing, flows, phone numbers
    │   └── templates/                   # Flow JSON with ${variable} ARN placeholders
    ├── lambda/                          # Lambda functions, IAM, permissions, SSM ARNs
    ├── s3/                              # Recordings, prompts, lambda package buckets
    └── kinesis/                         # CTR and agent event Kinesis streams
```

## First-Time Deploy (Clean Account)

### Step 1 — Bootstrap remote state (run once per environment account)
```bash
aws s3 mb s3://capitalrx-terraform-state-uat --region us-east-1

aws dynamodb create-table \
  --table-name capitalrx-terraform-locks-uat \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

### Step 2 — Create the lambda S3 bucket first and upload packages
```bash
terraform init -backend-config=envs/backend-uat.hcl
terraform apply -target=module.s3 -var-file=envs/uat.tfvars
```

Upload your Lambda zip files to the bucket that was just created:
```bash
aws s3 cp TFN_Lookup.zip             s3://capitalrx-uat-lambda-packages/
aws s3 cp sfInvokeAPI.zip            s3://capitalrx-uat-lambda-packages/
aws s3 cp get-call-details.zip       s3://capitalrx-uat-lambda-packages/
aws s3 cp connect-routing.zip        s3://capitalrx-uat-lambda-packages/
aws s3 cp get-control-data.zip       s3://capitalrx-uat-lambda-packages/
```

### Step 3 — Full apply
```bash
terraform apply -var-file=envs/uat.tfvars
```

This creates in order:
1. S3 buckets (recordings, prompts, lambda packages)
2. Kinesis streams (CTR, agent events)
3. Lambda functions + IAM + permissions
4. Connect instance (`capitalrx-uat`)
5. Hours of operation, queues, routing profile
6. Flow modules (Caller Auth Member, Caller Auth Prescriber)
7. Referenced flows (disconnect, view)
8. Primary flows (Customer Care Standard, External IVR x2)
9. Phone number claims + flow associations (UAT/prod only)
10. Connect instance storage configs (recordings → S3, CTR/agent → Kinesis)

## Subsequent Applies

Re-running `terraform apply` after initial deploy is safe — Terraform detects
and corrects drift only on managed resources. Manually created resources are
unaffected.

```bash
terraform plan -var-file=envs/uat.tfvars   # preview changes
terraform apply -var-file=envs/uat.tfvars  # apply
```

## Switching Environments

Each environment uses a separate backend. Re-init when switching:

```bash
# Switch to prod
terraform init -backend-config=envs/backend-prod.hcl -reconfigure
terraform apply -var-file=envs/prod.tfvars
```

## Adding Phone Numbers (Prod)

Edit `envs/prod.tfvars` and add entries to the `phone_numbers` list:
```hcl
{
  phone_number     = ""                    # empty = AWS auto-assigns
  description      = "CapitalRx Prod Spanish Line"
  contact_flow_key = "customer_care"       # customer_care | external_ivr_inbound | external_ivr
  country_code     = "US"
  type             = "DID"                 # DID | TOLL_FREE
}
```

## ARN Substitution Reference

All staging ARNs in contact flow templates have been replaced with variables:

| Template Variable | Resource |
|---|---|
| `${lambda_tfn_lookup}` | TFN_Lookup Lambda |
| `${lambda_sf_invoke_api}` | sfInvokeAPI Lambda |
| `${lambda_get_call_details}` | get-call-details Lambda |
| `${lambda_connect_routing}` | connect-routing Lambda |
| `${lambda_get_control_data}` | get-control-data Lambda |
| `${queue_arn_basic}` | BasicQueue (data source) |
| `${queue_arn_member_agent}` | CapRX-Member Agent |
| `${queue_arn_member_agent_spanish}` | CapRX-Member Agent Spanish |
| `${queue_arn_prescriber}` | CapRX-Prescriber |
| `${queue_arn_pharmacy_help_desk}` | CapRX-Pharmacy Help Desk |
| `${flow_arn_disconnect}` | Sample disconnect flow |
| `${flow_arn_view}` | View flow |
| `${module_id_caller_auth_member}` | Caller Auth Member module |
| `${module_id_caller_auth_prescriber}` | Caller Auth Prescriber/Pharmacy module |

## Lambda Runtime Configuration

Update `modules/lambda/main.tf` locals with the correct runtime/handler for each function
before deploying. Current values are placeholders (`nodejs18.x`).
