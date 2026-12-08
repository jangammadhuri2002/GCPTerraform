#!/usr/bin/env bash
# ==============================================================================
# Appraiso CIS Controls v8.1: Multi-Project & Multi-Account Secrets & Logs Tool
# Cross-Platform Bash Pipeline for Linux, macOS, WSL, and Google Cloud Shell
# ==============================================================================

set -euo pipefail

PROJECT_ID=""
ACCOUNT=""
ENVIRONMENT=""
OUTPUT_DIR="CIS3Files"
EVIDENCE_BUCKET=""
SKIP_UPLOAD=false

usage() {
    echo "Usage: $0 [-p PROJECT_ID] [-a ACCOUNT] [-e ENVIRONMENT] [-o OUTPUT_DIR] [-b EVIDENCE_BUCKET] [--skip-upload]"
    echo ""
    echo "Options:"
    echo "  -p, --project-id       Target GCP Project ID (e.g., smart-audit-engine-npd, newaiproject-510015)"
    echo "  -a, --account          GCP Account email to authenticate with"
    echo "  -e, --environment      Target environment tier: dev | qa | prod"
    echo "  -o, --output-dir       Local directory to save matrices (default: CIS3Files)"
    echo "  -b, --evidence-bucket  GCS Bucket for audit archiving"
    echo "  --skip-upload          Skip uploading to Google Cloud Storage"
    echo "  -h, --help             Show this help message"
    exit 1
}

# Parse Command Line Arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--project-id) PROJECT_ID="$2"; shift 2 ;;
        -a|--account) ACCOUNT="$2"; shift 2 ;;
        -e|--environment) ENVIRONMENT="$2"; shift 2 ;;
        -o|--output-dir) OUTPUT_DIR="$2"; shift 2 ;;
        -b|--evidence-bucket) EVIDENCE_BUCKET="$2"; shift 2 ;;
        --skip-upload) SKIP_UPLOAD=true; shift ;;
        -h|--help) usage ;;
        *) echo "Unknown option: $1"; usage ;;
    esac
done

echo "================================================================================"
echo " APPRAISO MULTI-PROJECT SECRETS & LOGS CLASSIFICATION TOOL"
echo "================================================================================"

# 1. Detect / Resolve Project ID
if [[ -z "$PROJECT_ID" ]]; then
    ACTIVE_PROJ=$(gcloud config get-value project --quiet 2>/dev/null || true)
    if [[ -n "$ACTIVE_PROJ" && "$ACTIVE_PROJ" != "(unset)" ]]; then
        PROJECT_ID="$ACTIVE_PROJ"
        echo "[Info] Auto-detected active gcloud project: $PROJECT_ID"
    else
        read -rp "Please enter the target GCP Project ID: " PROJECT_ID
    fi
fi

# 2. Detect / Resolve Account
if [[ -n "$ACCOUNT" ]]; then
    echo "[Info] Setting active gcloud account to: $ACCOUNT"
    gcloud config set account "$ACCOUNT" --quiet 2>/dev/null || true
else
    ACCOUNT=$(gcloud config get-value account --quiet 2>/dev/null || echo "default-account")
    echo "[Info] Using active gcloud account: $ACCOUNT"
fi

# 3. Detect / Resolve Environment
if [[ -z "$ENVIRONMENT" ]]; then
    LOWER_PROJ=$(echo "$PROJECT_ID" | tr '[:upper:]' '[:lower:]')
    if [[ "$LOWER_PROJ" =~ (prd|prod) ]]; then
        ENVIRONMENT="prod"
    elif [[ "$LOWER_PROJ" =~ (qa|uat|test) ]]; then
        ENVIRONMENT="qa"
    else
        ENVIRONMENT="dev"
    fi
    echo "[Info] Inferred environment tier: $ENVIRONMENT"
fi

mkdir -p "$OUTPUT_DIR"

if [[ -z "$EVIDENCE_BUCKET" ]]; then
    EVIDENCE_BUCKET="${PROJECT_ID}-appraiso-evidence-${ENVIRONMENT}"
fi

echo ""
echo "Execution Parameters:"
echo " - Project ID     : $PROJECT_ID"
echo " - Account        : $ACCOUNT"
echo " - Environment    : $ENVIRONMENT"
echo " - Output Dir     : $OUTPUT_DIR"
echo " - Evidence Bucket: gs://$EVIDENCE_BUCKET/cis-evidence/"
echo "--------------------------------------------------------------------------------"

# Run Python Matrix Engine
PY_ARGS=(
    "scripts/fetch_secrets_and_logs_matrix.py"
    "--project-id" "$PROJECT_ID"
    "--account" "$ACCOUNT"
    "--environment" "$ENVIRONMENT"
    "--output-dir" "$OUTPUT_DIR"
    "--evidence-bucket" "$EVIDENCE_BUCKET"
)

if [[ "$SKIP_UPLOAD" == "true" ]]; then
    PY_ARGS+=("--skip-upload")
fi

python3 "${PY_ARGS[@]}" || python "${PY_ARGS[@]}"

echo "================================================================================"
echo " EXECUTION FINISHED SUCCESSFULLY FOR: $PROJECT_ID ($ENVIRONMENT)"
echo "================================================================================"
