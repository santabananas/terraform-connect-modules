#!/bin/bash
# =============================================================================
# bootstrap.sh
# One-time setup of Terraform remote state infrastructure per AWS account.
#
# Usage:   bash bootstrap.sh <environment> <profile>
# Example: bash bootstrap.sh sandbox connect-sandbox
#          bash bootstrap.sh uat     connect-uat
#          bash bootstrap.sh prod    connect-prod
# =============================================================================

set -euo pipefail

ENV=${1:-}
PROFILE=${2:-}
REGION="us-east-1"
STATE_BUCKET="capitalrx-terraform-state-${ENV}"
LOCK_TABLE="capitalrx-terraform-locks-${ENV}"

# ── Validation ────────────────────────────────────────────────────────────────
if [ -z "$ENV" ] || [ -z "$PROFILE" ]; then
  echo "Usage: bash bootstrap.sh <environment> <profile>"
  echo "       bash bootstrap.sh sandbox connect-sandbox"
  exit 1
fi

VALID_ENVS=("sandbox" "staging" "uat" "prod")
VALID=false
for e in "${VALID_ENVS[@]}"; do
  [ "$e" == "$ENV" ] && VALID=true
done

if [ "$VALID" = false ]; then
  echo "Error: environment must be one of: sandbox, staging, uat, prod"
  exit 1
fi

# ── Confirm account ───────────────────────────────────────────────────────────
echo ""
echo "Bootstrapping Terraform state for: $ENV"
echo "AWS profile : $PROFILE"
echo "Region      : $REGION"
echo "State bucket: $STATE_BUCKET"
echo "Lock table  : $LOCK_TABLE"
echo ""

ACCOUNT=$(aws sts get-caller-identity --profile "$PROFILE" --query Account --output text)
echo "AWS account : $ACCOUNT"
echo ""
read -rp "Confirm? (yes/no): " CONFIRM
[ "$CONFIRM" != "yes" ] && echo "Aborted." && exit 0

# ── S3 state bucket ───────────────────────────────────────────────────────────
echo ""
echo "[1/4] Creating S3 state bucket..."
if aws s3api head-bucket --bucket "$STATE_BUCKET" --profile "$PROFILE" 2>/dev/null; then
  echo "      Already exists — skipping."
else
  aws s3 mb "s3://${STATE_BUCKET}" --region "$REGION" --profile "$PROFILE"
  echo "      Created."
fi

# ── Versioning ────────────────────────────────────────────────────────────────
echo "[2/4] Enabling bucket versioning..."
aws s3api put-bucket-versioning \
  --bucket "$STATE_BUCKET" \
  --versioning-configuration Status=Enabled \
  --profile "$PROFILE"
echo "      Done."

# ── Block public access ───────────────────────────────────────────────────────
echo "[3/4] Blocking public access on state bucket..."
aws s3api put-public-access-block \
  --bucket "$STATE_BUCKET" \
  --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true" \
  --profile "$PROFILE"
echo "      Done."

# ── DynamoDB lock table ───────────────────────────────────────────────────────
echo "[4/4] Creating DynamoDB lock table..."
if aws dynamodb describe-table --table-name "$LOCK_TABLE" --profile "$PROFILE" --region "$REGION" 2>/dev/null; then
  echo "      Already exists — skipping."
else
  aws dynamodb create-table \
    --table-name "$LOCK_TABLE" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "$REGION" \
    --profile "$PROFILE"
  echo "      Created."
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo "Bootstrap complete for '$ENV' (account: $ACCOUNT)"
echo ""
echo "Next steps:"
echo "  terraform init -backend-config=envs/backend-${ENV}.hcl"
echo "  terraform plan -var-file=envs/${ENV}.tfvars"
echo "  terraform apply -var-file=envs/${ENV}.tfvars"
