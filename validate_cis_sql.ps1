# ==============================================================================
# CIS Controls v8.1 (Safeguards 3.2, 3.3, 3.4, 3.7, 3.10, 3.11) Cloud SQL Validation
# Validates Cloud SQL compliance and exports auditor evidence in JSON & CSV formats.
# ==============================================================================

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectId = "",

    [Parameter(Mandatory=$false)]
    [string]$InstanceName = "",

    [Parameter(Mandatory=$false)]
    [string]$TargetBucket = ""
)

if (-not $ProjectId) {
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
}

if (-not $ProjectId) {
    Write-Host "[!] Usage: .\validate_cis_sql.ps1 -ProjectId <GCP_PROJECT_ID> [-InstanceName <SQL_INSTANCE_NAME>]" -ForegroundColor Red
    exit 1
}

if (-not $InstanceName) {
    Write-Host "[*] Auto-discovering Cloud SQL instances in project: $ProjectId..." -ForegroundColor Cyan
    $instances = (gcloud sql instances list --project="$ProjectId" --format="value(name)" 2>$null)
    if ($instances) {
        $InstanceName = ($instances | Select-Object -First 1).Trim()
        Write-Host "    Found instance: $InstanceName" -ForegroundColor Green
    } else {
        Write-Host "[!] No Cloud SQL instances found in project '$ProjectId'." -ForegroundColor Yellow
        Write-Host "    Pass -InstanceName explicitly if provisioned in another project." -ForegroundColor Yellow
        exit 1
    }
}

if (-not $TargetBucket) {
    $TargetBucket = "${ProjectId}-appraiso-evidence-dev"
}

$TIMESTAMP = Get-Date -Format "yyyyMMdd_HHmmss"
$EVIDENCE_FILE = "CIS_3_SQL_Evidence_${TIMESTAMP}.json"
$EVIDENCE_CSV = "CIS_3_SQL_Evidence_${TIMESTAMP}.csv"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Starting CIS Cloud SQL Validation: $InstanceName" -ForegroundColor Cyan
Write-Host " Project: $ProjectId" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Inspect Instance Details & Security Settings
Write-Host "`n[*] Step 1: Querying Cloud SQL Configuration (CIS 3.2, 3.3, 3.4, 3.7, 3.10)..." -ForegroundColor Yellow
gcloud sql instances describe "$InstanceName" `
  --project="$ProjectId" `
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
Write-Host "`n[*] Step 2: Validating Database Security Flags (CIS 6.3.2, 6.3.7)..." -ForegroundColor Yellow
gcloud sql instances describe "$InstanceName" `
  --project="$ProjectId" `
  --format="table(settings.databaseFlags[].name:label='FLAG NAME', settings.databaseFlags[].value:label='VALUE')"

# 3. Export Machine-Readable JSON Evidence
Write-Host "`n[*] Step 3: Saving Full Machine-Readable JSON & CSV Evidence for Auditor..." -ForegroundColor Yellow
gcloud sql instances describe "$InstanceName" `
  --project="$ProjectId" `
  --format="json(name, databaseVersion, region, state, settings.tier, settings.deletionProtectionEnabled, settings.ipConfiguration, settings.backupConfiguration, settings.databaseFlags, userLabels)" | Out-File -FilePath "$EVIDENCE_FILE" -Encoding utf8

gcloud sql instances describe "$InstanceName" `
  --project="$ProjectId" `
  --format="csv(name:label='INSTANCE_NAME', databaseVersion:label='DATABASE_VERSION', region:label='REGION', settings.ipConfiguration.ipv4Enabled:label='PUBLIC_IP_ENABLED', settings.ipConfiguration.sslMode:label='SSL_MODE', settings.deletionProtectionEnabled:label='DELETION_PROTECTION', settings.backupConfiguration.enabled:label='BACKUP_ENABLED', settings.backupConfiguration.pointInTimeRecoveryEnabled:label='PITR_ENABLED', userLabels.category_id:label='CATEGORY_ID', userLabels.data_class:label='DATA_CLASS', userLabels.public_access:label='PUBLIC_ACCESS', userLabels.confidentiality_status:label='CONFIDENTIALITY_STATUS')" | Out-File -FilePath "$EVIDENCE_CSV" -Encoding utf8

# 4. Upload Evidence to Evidence Bucket (if available)
Write-Host "`n[*] Step 4: Archiving Evidence to gs://${TargetBucket}/cis-evidence/ ..." -ForegroundColor Yellow
try {
    gcloud storage cp "$EVIDENCE_FILE" "$EVIDENCE_CSV" "gs://${TargetBucket}/cis-evidence/" 2>$null
    Write-Host "    Successfully uploaded to gs://${TargetBucket}/cis-evidence/" -ForegroundColor Green
} catch {
    Write-Host "    [Notice] Target bucket not accessible or in another project. Saved locally." -ForegroundColor Yellow
}

Write-Host "`n==========================================================" -ForegroundColor Cyan
Write-Host " Cloud SQL Evidence generated successfully:" -ForegroundColor Green
Write-Host "   JSON: $EVIDENCE_FILE" -ForegroundColor Green
Write-Host "   CSV:  $EVIDENCE_CSV" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Cyan
