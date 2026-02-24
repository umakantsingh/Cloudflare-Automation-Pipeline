#!/bin/bash
###############################################################################
# init-backend.sh — Create S3 bucket and DynamoDB table for Terraform state
# Domain: umakant.us
#
# Usage: ./scripts/init-backend.sh [region]
###############################################################################

set -euo pipefail

REGION="${1:-us-east-1}"
BUCKET="umakant-us-terraform-state"
TABLE="terraform-state-lock"

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Terraform State Backend Setup — umakant.us              ║"
echo "║  Region: ${REGION}                                         ║"
echo "╚═══════════════════════════════════════════════════════════╝"

# ─── Create S3 Bucket ─────────────────────────────────────────────────────────
echo ""
echo "📦 Creating S3 bucket: ${BUCKET}..."

if aws s3api head-bucket --bucket "${BUCKET}" 2>/dev/null; then
    echo "   Bucket already exists. Skipping."
else
    if [ "${REGION}" = "us-east-1" ]; then
        aws s3api create-bucket --bucket "${BUCKET}" --region "${REGION}"
    else
        aws s3api create-bucket --bucket "${BUCKET}" --region "${REGION}" \
            --create-bucket-configuration LocationConstraint="${REGION}"
    fi
    echo "   ✅ Bucket created."
fi

# Enable versioning
echo "   Enabling versioning..."
aws s3api put-bucket-versioning --bucket "${BUCKET}" \
    --versioning-configuration Status=Enabled
echo "   ✅ Versioning enabled."

# Enable encryption
echo "   Enabling encryption..."
aws s3api put-bucket-encryption --bucket "${BUCKET}" \
    --server-side-encryption-configuration '{
        "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
    }'
echo "   ✅ Encryption enabled."

# Block public access
echo "   Blocking public access..."
aws s3api put-public-access-block --bucket "${BUCKET}" \
    --public-access-block-configuration \
    "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
echo "   ✅ Public access blocked."

# ─── Create DynamoDB Table ────────────────────────────────────────────────────
echo ""
echo "🔒 Creating DynamoDB table: ${TABLE}..."

if aws dynamodb describe-table --table-name "${TABLE}" --region "${REGION}" 2>/dev/null; then
    echo "   Table already exists. Skipping."
else
    aws dynamodb create-table \
        --table-name "${TABLE}" \
        --attribute-definitions AttributeName=LockID,AttributeType=S \
        --key-schema AttributeName=LockID,KeyType=HASH \
        --billing-mode PAY_PER_REQUEST \
        --region "${REGION}"
    echo "   ✅ Table created."
fi

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "✅ Backend setup complete!"
echo ""
echo "Add this to your backend.tf:"
echo ""
echo '  backend "s3" {'
echo "    bucket         = \"${BUCKET}\""
echo '    key            = "cloudflare/terraform.tfstate"'
echo "    region         = \"${REGION}\""
echo "    encrypt        = true"
echo "    dynamodb_table = \"${TABLE}\""
echo "  }"
echo ""
echo "Then run: terraform init"
echo "═══════════════════════════════════════════════════════════"
