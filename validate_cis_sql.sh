#!/usr/bin/env bash
# ==============================================================================
# CIS Controls v8.1 (Safeguards 3.2, 3.3, 3.4, 3.7, 3.10, 3.11) Cloud SQL Validation
# Validates Cloud SQL compliance and exports auditor evidence in JSON & CSV formats.
# ==============================================================================

set -e

PROJECT_ID="$1"
INSTANCE_NAME="$2"
TARGET_BUCKET="${3:-${PROJECT_ID}-appraiso-evidence-dev}"

if [ -z "$PROJECT_ID" ]; then
  PROJECT_ID=$(gcloud config get-value project 2>/dev/null || true)
fi

if [ -z "$PROJECT_ID" ]; then
  echo "Usage: ./validate_cis_sql.sh <GCP_PROJECT_ID> [INSTANCE_NAME] [TARGET_BUCKET]"
  exit 1
fi

if [ -z "$INSTANCE_NAME" ]; then
  echo "[*] Auto-discovering Cloud SQL instances in project: $PROJECT_ID..."
  INSTANCE_NAME=$(gcloud sql instances list --project="$PROJECT_ID" --format="value(name)" 2>/dev/null | head -n 1 || true)
  if [ -z "$INSTANCE_NAME" ]; then
    echo "[!] No Cloud SQL instances found in project '$PROJECT_ID'."
    echo "    Pass instance name as 2nd argument: ./validate_cis_sql.sh $PROJECT_ID <INSTANCE_NAME>"
    exit 1
  fi
  echo "    Found instance: $INSTANCE_NAME"
fi

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
EVIDENCE_FILE="CIS_3_SQL_Evidence_${TIMESTAMP}.json"
EVIDENCE_CSV="CIS_3_SQL_Evidence_${TIMESTAMP}.csv"

echo "=========================================================="
echo " Starting CIS Cloud SQL Validation: $INSTANCE_NAME"
echo " Project: $PROJECT_ID"
echo "=========================================================="

# 1. Inspect Instance Details & Security Settings
echo ""
echo "[*] Step 1: Querying Cloud SQL Configuration (CIS 3.2, 3.3, 3.4, 3.7, 3.10)..."
gcloud sql instances describe "$INSTANCE_NAME" \
  --project="$PROJECT_ID" \
  --format="table(
    name,
    settings.ipConfiguration.ipv4Enabled:label='PUBLIC IP (Must be False - CIS 3.3)',
    settings.ipConfiguration.sslMode:label='SSL MODE (Must be ENCRYPTED_ONLY - CIS 3.10)',
    settings.deletionProtectionEnabled:label='DELETION PROTECTION (CIS 3.4)',
    settings.backupConfiguration.enabled:label='BACKUPS ACTIVE (CIS 3.4)',
    settings.backupConfiguration.pointInTimeRecoveryEnabled:label='PITR (CIS 3.4)',
    userLabels.data_class:label='TIER (CIS 3.7)',
    userLabels.category_id:label='CATEGORY (CIS 3.2)'
  )"

# 2. Check Database Hardening Flags
echo ""
echo "[*] Step 2: Validating Database Security Flags (CIS 6.3.2, 6.3.7)..."
gcloud sql instances describe "$INSTANCE_NAME" \
  --project="$PROJECT_ID" \
  --format="table(settings.databaseFlags[].name:label='FLAG NAME', settings.databaseFlags[].value:label='VALUE')"

# 3. Export Machine-Readable JSON Evidence
echo ""
echo "[*] Step 3: Saving Full Machine-Readable JSON & CSV Evidence for Auditor..."
gcloud sql instances describe "$INSTANCE_NAME" \
  --project="$PROJECT_ID" \
  --format="json(name, databaseVersion, region, state, settings.tier, settings.deletionProtectionEnabled, settings.ipConfiguration, settings.backupConfiguration, settings.databaseFlags, userLabels)" > "$EVIDENCE_FILE"

gcloud sql instances describe "$INSTANCE_NAME" \
  --project="$PROJECT_ID" \
  --format="csv(name:label='INSTANCE_NAME', databaseVersion:label='DATABASE_VERSION', region:label='REGION', settings.ipConfiguration.ipv4Enabled:label='PUBLIC_IP_ENABLED', settings.ipConfiguration.sslMode:label='SSL_MODE', settings.deletionProtectionEnabled:label='DELETION_PROTECTION', settings.backupConfiguration.enabled:label='BACKUP_ENABLED', settings.backupConfiguration.pointInTimeRecoveryEnabled:label='PITR_ENABLED', userLabels.category_id:label='CATEGORY_ID', userLabels.data_class:label='DATA_CLASS', userLabels.public_access:label='PUBLIC_ACCESS', userLabels.confidentiality_status:label='CONFIDENTIALITY_STATUS')" > "$EVIDENCE_CSV"

# 4. Upload Evidence to Evidence Bucket (if available)
echo ""
echo "[*] Step 4: Archiving Evidence to gs://${TARGET_BUCKET}/cis-evidence/ ..."
if gcloud storage cp "$EVIDENCE_FILE" "$EVIDENCE_CSV" "gs://${TARGET_BUCKET}/cis-evidence/" 2>/dev/null; then
  echo "    Successfully uploaded to gs://${TARGET_BUCKET}/cis-evidence/"
else
  echo "    [Notice] Target bucket not accessible or in another project. Saved locally."
fi

echo "=========================================================="
echo " Cloud SQL Evidence generated successfully:"
echo "   JSON: $EVIDENCE_FILE"
echo "   CSV:  $EVIDENCE_CSV"
echo "=========================================================="
