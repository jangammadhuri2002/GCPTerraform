#!/bin/bash
set -e

PROJECT_ID="project-3b2c7ea8-1c3e-4687-b38"

echo "Setting active project to $PROJECT_ID..."
gcloud config set project "$PROJECT_ID"

echo "Enabling required GCP APIs..."
gcloud services enable \
  compute.googleapis.com \
  iam.googleapis.com \
  iap.googleapis.com \
  --project="$PROJECT_ID"

echo "Bootstrap complete! You can now run:"
echo "  terraform init"
echo "  terraform plan"
echo "  terraform apply"
