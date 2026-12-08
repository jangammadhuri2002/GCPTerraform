#!/usr/bin/env bash
# ==============================================================================
# Cloud Run Job Entrypoint: Automated CIS-Compliant Cloud SQL Deployer
# Uses Google Cloud Native Metadata Server (ADC) — No WIF or Keys required!
# ==============================================================================
set -e

echo "=========================================================="
echo " Starting Cloud Run Terraform Job for Cloud SQL"
echo "=========================================================="

# 1. Validate required environment variables
if [ -z "$PROJECT_ID" ]; then
  echo "[!] Error: PROJECT_ID environment variable is required."
  exit 1
fi

if [ -z "$VPC_NETWORK_ID" ]; then
  echo "[!] Error: VPC_NETWORK_ID environment variable is required."
  echo "    Example: projects/${PROJECT_ID}/global/networks/default"
  exit 1
fi

REGION="${REGION:-us-central1}"
ENVIRONMENT="${ENVIRONMENT:-prod}"
ACTION="${ACTION:-apply}"
SQL_TIER="${SQL_TIER:-db-custom-2-7680}"
DB_VERSION="${SQL_DATABASE_VERSION:-SQLSERVER_2019_STANDARD}"
DB_NAME="${DB_NAME:-appraiso_db}"

echo "[*] Target GCP Project : ${PROJECT_ID}"
echo "[*] Target Region      : ${REGION}"
echo "[*] Target Environment : ${ENVIRONMENT}"
echo "[*] Private VPC Network: ${VPC_NETWORK_ID}"
echo "[*] SQL Machine Tier   : ${SQL_TIER}"
echo "[*] Database Engine    : ${DB_VERSION}"
echo "[*] Action to Perform  : ${ACTION}"
echo "=========================================================="

cd /app/infra

# 2. Terraform Init
echo ""
echo "[*] Step 1: Initializing Terraform..."
if [ -n "$TF_STATE_BUCKET" ]; then
  echo "    Using remote GCS state backend: gs://${TF_STATE_BUCKET}/cloudsql/state"
  terraform init \
    -backend-config="bucket=${TF_STATE_BUCKET}" \
    -backend-config="prefix=cloudsql/state"
else
  echo "    [Notice] No TF_STATE_BUCKET specified. Initializing with local container state."
  terraform init -backend=false
fi

# 3. Build Variable Arguments
VAR_ARGS=(
  -var="project_id=${PROJECT_ID}"
  -var="region=${REGION}"
  -var="environment=${ENVIRONMENT}"
  -var="vpc_network_id=${VPC_NETWORK_ID}"
  -var="sql_tier=${SQL_TIER}"
  -var="sql_database_version=${DB_VERSION}"
  -var="db_name=${DB_NAME}"
  -var="enable_sql_instance=true"
)

# 4. Execute Action
if [ "$ACTION" = "plan" ]; then
  echo ""
  echo "[*] Step 2: Executing Terraform Plan (Targeting Cloud SQL only)..."
  terraform plan \
    -target=google_sql_database_instance.appraiso_sqlserver \
    -target=google_sql_database.appraiso_db \
    "${VAR_ARGS[@]}"

elif [ "$ACTION" = "destroy" ]; then
  echo ""
  echo "[!] Step 2: Executing Terraform Destroy (Targeting Cloud SQL only)..."
  terraform destroy -auto-approve \
    -target=google_sql_database_instance.appraiso_sqlserver \
    -target=google_sql_database.appraiso_db \
    "${VAR_ARGS[@]}"

else
  echo ""
  echo "[*] Step 2: Executing Terraform Apply (Targeting Cloud SQL only)..."
  terraform apply -auto-approve \
    -target=google_sql_database_instance.appraiso_sqlserver \
    -target=google_sql_database.appraiso_db \
    "${VAR_ARGS[@]}"

  echo ""
  echo "=========================================================="
  echo " [SUCCESS] Cloud SQL Instance Provisioned Successfully!"
  echo " CIS Controls Enforced: 3.2, 3.3, 3.4, 3.7, 3.10, 3.11"
  echo " Public IP: FALSE (Private VPC Access Only)"
  echo " SSL Mode: ENCRYPTED_ONLY (TLS/SSL Enforced)"
  echo " Deletion Protection: TRUE"
  echo " Automated Backups & PITR: ACTIVE (30 Days)"
  echo "=========================================================="
fi
