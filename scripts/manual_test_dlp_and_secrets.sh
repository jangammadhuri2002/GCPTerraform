#!/usr/bin/env bash
# ==============================================================================
# APPRAISO MANUAL TESTING & AUDIT VERIFICATION SCRIPT (GCP Cloud Shell)
# Verifies:
#   1. Secret Manager CIS 3.7 Classification, 90-Day Rotation & Zero-Payload Exposure
#   2. Cloud Logging Compliance Archive Sink to GCS (Two-Tier Architecture)
#   3. Sensitive Data Protection (Cloud DLP) PII Discovery & Findings
# ==============================================================================

set -e

# Default variables (Override by passing environment variables or arguments)
PROJECT_ID="${1:-$(gcloud config get-value project 2>/dev/null)}"
REGION="${2:-us-central1}"
ENVIRONMENT="${3:-npd}"

if [ -z "$PROJECT_ID" ] || [ "$PROJECT_ID" == "(unset)" ]; then
    echo "ERROR: No GCP Project ID specified or found in active gcloud config."
    echo "Usage: bash scripts/manual_test_dlp_and_secrets.sh <PROJECT_ID> [REGION] [ENV]"
    exit 1
fi

TEST_BUCKET="${PROJECT_ID}-appraiso-audit-test-${ENVIRONMENT}"
TEST_SECRET="appraiso-compliance-test-key-${ENVIRONMENT}"
TEST_SINK="appraiso-test-compliance-sink-${ENVIRONMENT}"

echo "================================================================================"
echo " APPRAISO MANUAL COMPLIANCE & DLP VERIFICATION RUNNER"
echo " Target Project : ${PROJECT_ID}"
echo " Target Region  : ${REGION}"
echo " Environment    : ${ENVIRONMENT}"
echo " Test Bucket    : gs://${TEST_BUCKET}"
echo " Test Secret    : ${TEST_SECRET}"
echo " Test Sink      : ${TEST_SINK}"
echo "================================================================================"

# Ensure required APIs are enabled
echo -e "\n[*] Step 0: Ensuring required GCP APIs are active..."
gcloud services enable \
  secretmanager.googleapis.com \
  logging.googleapis.com \
  dlp.googleapis.com \
  storage.googleapis.com \
  --project="${PROJECT_ID}" --quiet

# ------------------------------------------------------------------------------
# PHASE 1: SECRET MANAGER SECURITY & CLASSIFICATION (CIS 3.3, 3.4, 3.7, 3.14)
# ------------------------------------------------------------------------------
echo -e "\n[*] Step 1: Testing Secret Manager Security Posture..."

# 1.1 Create Test Secret with CIS 3.7 Classification Labels and 90-Day Rotation
echo "  -> Creating test secret with category_id=dc-08, classification_tier=restricted and 90-day rotation..."
gcloud secrets create "${TEST_SECRET}" \
  --project="${PROJECT_ID}" \
  --replication-policy="automatic" \
  --labels="category_id=dc-08,classification_tier=restricted,cis_control=cis-3-data-protection,environment=${ENVIRONMENT}" \
  --rotation-period="7776000s" \
  --quiet 2>/dev/null || echo "     (Secret already exists, proceeding)"

# 1.2 Add a sample secret payload
echo -n "Appraiso-Encrypted-Synthetic-Token-2026" | gcloud secrets versions add "${TEST_SECRET}" \
  --data-file=- \
  --project="${PROJECT_ID}" \
  --quiet

# 1.3 Verify metadata & zero-payload exposure in metadata logs (CIS 3.14)
echo "  -> Verifying metadata description (Note: Secret payload is NEVER logged):"
gcloud secrets describe "${TEST_SECRET}" --project="${PROJECT_ID}" --format="yaml(name, labels, rotation)"

# ------------------------------------------------------------------------------
# PHASE 2: CLOUD LOGGING ARCHIVE SINK TO GCS (CIS 3.13 / Two-Tier Defense)
# ------------------------------------------------------------------------------
echo -e "\n[*] Step 2: Testing Cloud Logging GCS Export Sink..."

# 2.1 Create temporary test GCS bucket
echo "  -> Ensuring test evidence bucket exists: gs://${TEST_BUCKET}..."
gcloud storage buckets create "gs://${TEST_BUCKET}" \
  --project="${PROJECT_ID}" \
  --location="${REGION}" \
  --uniform-bucket-level-access \
  --quiet 2>/dev/null || echo "     (Bucket already exists, proceeding)"

# 2.2 Create Cloud Logging Sink pointing to GCS
echo "  -> Creating logging sink: ${TEST_SINK}..."
gcloud logging sinks create "${TEST_SINK}" \
  "storage.googleapis.com/${TEST_BUCKET}" \
  --log-filter='logName:"appraiso-manual-audit-test"' \
  --project="${PROJECT_ID}" \
  --quiet 2>/dev/null || gcloud logging sinks update "${TEST_SINK}" "storage.googleapis.com/${TEST_BUCKET}" --log-filter='logName:"appraiso-manual-audit-test"' --project="${PROJECT_ID}" --quiet

# 2.3 Retrieve Sink Service Account and grant storage.objectCreator permissions
SINK_SA=$(gcloud logging sinks describe "${TEST_SINK}" --project="${PROJECT_ID}" --format="value(writerIdentity)")
echo "  -> Granting storage.objectCreator to Sink Service Account: ${SINK_SA}..."
gcloud storage buckets add-iam-policy-binding "gs://${TEST_BUCKET}" \
  --member="${SINK_SA}" \
  --role="roles/storage.objectCreator" \
  --quiet >/dev/null

# ------------------------------------------------------------------------------
# PHASE 3: EMIT SYNTHETIC AUDIT LOG WITH DUMMY PII
# ------------------------------------------------------------------------------
echo -e "\n[*] Step 3: Injecting synthetic audit log containing test PII..."
SAMPLE_LOG='{"event":"appraiso_compliance_simulation","user":"compliance-auditor@appraiso-test.com","vin":"1HGCR2F83HA123456","timestamp":"2026-10-28T00:00:00Z"}'

gcloud logging write appraiso-manual-audit-test \
  "${SAMPLE_LOG}" \
  --severity=INFO \
  --project="${PROJECT_ID}"

echo "  -> Log written to Cloud Logging. Verifying entry in log viewer:"
gcloud logging read 'logName:"appraiso-manual-audit-test"' --limit=1 --project="${PROJECT_ID}" --format="json(jsonPayload)"

# ------------------------------------------------------------------------------
# PHASE 4: SENSITIVE DATA PROTECTION (DLP) DISCOVERY SCAN
# ------------------------------------------------------------------------------
echo -e "\n[*] Step 4: Running Sensitive Data Protection (DLP) Inspection Scan..."

ACCESS_TOKEN=$(gcloud auth print-access-token)
JOB_ID="appraiso-dlp-test-$(date +%s)"

echo "  -> Triggering ad-hoc Cloud DLP Job (${JOB_ID}) targeting gs://${TEST_BUCKET}..."
DLP_RESP=$(curl -s -X POST \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "X-Goog-User-Project: ${PROJECT_ID}" \
  -H "Content-Type: application/json" \
  "https://dlp.googleapis.com/v2/projects/${PROJECT_ID}/locations/${REGION}/dlpJobs" \
  -d "{
    \"jobId\": \"${JOB_ID}\",
    \"inspectJob\": {
      \"storageConfig\": {
        \"cloudStorageOptions\": {
          \"fileSet\": {
            \"url\": \"gs://${TEST_BUCKET}/*\"
          }
        }
      },
      \"inspectConfig\": {
        \"infoTypes\": [
          {\"name\": \"EMAIL_ADDRESS\"},
          {\"name\": \"VEHICLE_IDENTIFICATION_NUMBER\"},
          {\"name\": \"PERSON_NAME\"}
        ],
        \"minLikelihood\": \"LIKELY\",
        \"limits\": {
          \"maxFindingsPerItem\": 10
        }
      }
    }
  }")

JOB_NAME=$(echo "$DLP_RESP" | grep -o '"name": *"[^"]*"' | head -1 | cut -d'"' -f4)

if [ -n "$JOB_NAME" ]; then
    echo "  -> Successfully initiated DLP Job: ${JOB_NAME}"
    echo "  -> Polling job status (waiting 10s)..."
    sleep 10
    curl -s -H "Authorization: Bearer ${ACCESS_TOKEN}" -H "X-Goog-User-Project: ${PROJECT_ID}" "https://dlp.googleapis.com/v2/${JOB_NAME}" | grep -E "(state|infoType|likelihood|count)" | head -20
else
    echo "  -> DLP Job response: ${DLP_RESP}"
fi

# ------------------------------------------------------------------------------
# SUMMARY & TEARDOWN REMINDER
# ------------------------------------------------------------------------------
echo -e "\n================================================================================"
echo " VERIFICATION COMPLETE!"
echo "================================================================================"
echo "When you are finished testing, clean up temporary test resources with:"
echo "  gcloud logging sinks delete ${TEST_SINK} --project=${PROJECT_ID} --quiet"
echo "  gcloud secrets delete ${TEST_SECRET} --project=${PROJECT_ID} --quiet"
echo "  gcloud storage rm -r gs://${TEST_BUCKET} --quiet"
echo "================================================================================"
