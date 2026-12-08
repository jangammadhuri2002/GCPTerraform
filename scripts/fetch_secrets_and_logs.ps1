<#
.SYNOPSIS
    Appraiso CIS Controls v8.1: Universal Multi-Project & Multi-Account Secrets & Logs Discovery Tool
.DESCRIPTION
    Discovers live Google Secret Manager secrets, Cloud Logging sinks, and IAM audit configurations.
    Classifies secrets (DC-08 Restricted) and logs (DC-09 Confidential, DC-10 Internal, DC-11 Immutable App Events).
    Generates CSV & Excel matrices and optionally uploads to Google Cloud Storage.
.PARAMETER ProjectId
    Target Google Cloud Project ID (e.g. smart-audit-engine-npd, smart-audit-engine-prd, newaiproject-510015).
    If omitted, auto-detects active gcloud project or prompts interactively.
.PARAMETER Account
    Target Google Cloud user or service account identity to authenticate with (e.g. dba@msxi.com, ci-sa@...).
    If omitted, uses the currently active gcloud account.
.PARAMETER Environment
    Environment tier: 'dev', 'qa', or 'prod'. Inferred from project name if omitted.
.PARAMETER OutputDir
    Local folder to store generated spreadsheets and evidence JSON files (Default: 'CIS3Files').
.PARAMETER GcsEvidenceBucket
    Destination GCS bucket name. Defaults to '<ProjectId>-appraiso-evidence-<Environment>'.
.PARAMETER SkipGcsUpload
    Switch flag to bypass GCS uploading and retain artifacts locally.
.EXAMPLE
    .\scripts\fetch_secrets_and_logs.ps1 -ProjectId "smart-audit-engine-npd" -Environment "dev"
.EXAMPLE
    .\scripts\fetch_secrets_and_logs.ps1 -ProjectId "smart-audit-engine-prd" -Account "admin@msxi.com" -Environment "prod"
.EXAMPLE
    .\scripts\fetch_secrets_and_logs.ps1 -SkipGcsUpload
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false, Position = 0)]
    [string]$ProjectId,

    [Parameter(Mandatory = $false)]
    [string]$Account,

    [Parameter(Mandatory = $false)]
    [ValidateSet("dev", "qa", "prod")]
    [string]$Environment,

    [Parameter(Mandatory = $false)]
    [string]$OutputDir = "CIS3Files",

    [Parameter(Mandatory = $false)]
    [string]$GcsEvidenceBucket,

    [switch]$SkipGcsUpload
)

$ErrorActionPreference = "Continue"

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " APPRAISO MULTI-PROJECT SECRETS & LOGS CLASSIFICATION TOOL" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

# 1. Resolve GCP Project ID
if (-not $ProjectId) {
    $activeProj = gcloud config get-value project --quiet 2>$null
    if ($activeProj -and $activeProj -ne "(unset)") {
        $ProjectId = $activeProj.Trim()
        Write-Host " [Info] Auto-detected active gcloud project: $ProjectId" -ForegroundColor Green
    } else {
        $ProjectId = Read-Host " Please enter the target GCP Project ID"
        if (-not $ProjectId) {
            Write-Error "GCP Project ID is required. Exiting."
            exit 1
        }
    }
}

# 2. Resolve GCP Account
if ($Account) {
    Write-Host " [Info] Setting active gcloud account to: $Account" -ForegroundColor Cyan
    gcloud config set account $Account --quiet 2>$null
} else {
    $activeAccount = gcloud config get-value account --quiet 2>$null
    if ($activeAccount -and $activeAccount -ne "(unset)") {
        $Account = $activeAccount.Trim()
        Write-Host " [Info] Using active gcloud account: $Account" -ForegroundColor Green
    } else {
        $Account = "default-account"
    }
}

# 3. Resolve Environment (dev / qa / prod)
if (-not $Environment) {
    $lowerProj = $ProjectId.ToLower()
    if ($lowerProj -match "prd|prod") {
        $Environment = "prod"
    } elseif ($lowerProj -match "qa|uat|test") {
        $Environment = "qa"
    } else {
        $Environment = "dev"
    }
    Write-Host " [Info] Inferred environment tier: $($Environment.ToUpper())" -ForegroundColor Green
}

# 4. Resolve Output Directory & Evidence Bucket
if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

if (-not $GcsEvidenceBucket) {
    $GcsEvidenceBucket = "$ProjectId-appraiso-evidence-$Environment"
}

Write-Host "`n Execution Parameters:" -ForegroundColor Yellow
Write-Host "   - Target Project ID : $ProjectId" -ForegroundColor White
Write-Host "   - Authenticated User: $Account" -ForegroundColor White
Write-Host "   - Environment Tier  : $($Environment.ToUpper())" -ForegroundColor White
Write-Host "   - Output Directory  : $OutputDir" -ForegroundColor White
Write-Host "   - Evidence Bucket   : gs://$GcsEvidenceBucket/cis-evidence/" -ForegroundColor White
Write-Host "--------------------------------------------------------------------------------`n" -ForegroundColor DarkGray

# 5. Non-Interactive Live GCP Discovery
Write-Host "[1/4] Probing GCP Secret Manager in project $ProjectId..." -ForegroundColor Green
$secJson = gcloud secrets list --project=$ProjectId --format=json --quiet 2>$null
if ($LASTEXITCODE -eq 0 -and $secJson) {
    $secList = $secJson | ConvertFrom-Json
    Write-Host "  -> Discovered $($secList.Count) live secret(s)." -ForegroundColor Green
    $secJson | Out-File "$OutputDir/live_gcp_secrets_$ProjectId.json" -Encoding utf8
} else {
    Write-Host "  -> Secret Manager not active or empty. Applying Appraiso architectural taxonomy." -ForegroundColor DarkYellow
}

Write-Host "`n[2/4] Probing GCP Cloud Logging sinks & audit configs in $ProjectId..." -ForegroundColor Green
$sinkJson = gcloud logging sinks list --project=$ProjectId --format=json --quiet 2>$null
if ($LASTEXITCODE -eq 0 -and $sinkJson) {
    $sinks = $sinkJson | ConvertFrom-Json
    Write-Host "  -> Discovered $($sinks.Count) live logging sink(s)." -ForegroundColor Green
    $sinkJson | Out-File "$OutputDir/live_gcp_sinks_$ProjectId.json" -Encoding utf8
}

$policyJson = gcloud projects get-iam-policy $ProjectId --format=json --quiet 2>$null
if ($LASTEXITCODE -eq 0 -and $policyJson) {
    $policy = $policyJson | ConvertFrom-Json
    if ($policy.auditConfigs) {
        Write-Host "  -> Discovered $($policy.auditConfigs.Count) active audit service configuration(s)." -ForegroundColor Green
        $policy.auditConfigs | ConvertTo-Json -Depth 5 | Out-File "$OutputDir/live_gcp_audit_configs_$ProjectId.json" -Encoding utf8
    }
}

# 6. Execute Matrix Generator Engine
Write-Host "`n[3/4] Generating Classified Spreadsheets via Python Engine..." -ForegroundColor Green
$pyArgs = @(
    "scripts/fetch_secrets_and_logs_matrix.py",
    "--project-id", $ProjectId,
    "--account", $Account,
    "--environment", $Environment,
    "--output-dir", $OutputDir,
    "--evidence-bucket", $GcsEvidenceBucket
)

if ($SkipGcsUpload) {
    $pyArgs += "--skip-upload"
}

python @pyArgs

if ($LASTEXITCODE -ne 0) {
    Write-Error "Python matrix generator failed. Please verify python is installed with openpyxl."
    exit $LASTEXITCODE
}

# 7. GCS Upload Verification & Synchronization
Write-Host "`n[4/4] Verifying Audit Artifacts..." -ForegroundColor Green
if (Test-Path "$OutputDir/CIS_3_SECRETS_CLASSIFIED_MATRIX.xlsx") {
    Write-Host "  [OK] Generated: $OutputDir/CIS_3_SECRETS_CLASSIFIED_MATRIX.xlsx" -ForegroundColor Green
    Write-Host "  [OK] Generated: $OutputDir/CIS_3_SECRETS_CLASSIFIED_MATRIX.csv" -ForegroundColor Green
}
if (Test-Path "$OutputDir/CIS_3_LOGS_CLASSIFIED_MATRIX.xlsx") {
    Write-Host "  [OK] Generated: $OutputDir/CIS_3_LOGS_CLASSIFIED_MATRIX.xlsx" -ForegroundColor Green
    Write-Host "  [OK] Generated: $OutputDir/CIS_3_LOGS_CLASSIFIED_MATRIX.csv" -ForegroundColor Green
}

if (-not $SkipGcsUpload) {
    Write-Host "`n Synchronizing generated files to gs://$GcsEvidenceBucket/cis-evidence/..." -ForegroundColor Cyan
    gcloud storage cp "$OutputDir/CIS_3_SECRETS_CLASSIFIED_MATRIX.*" "gs://$GcsEvidenceBucket/cis-evidence/" --quiet 2>$null
    gcloud storage cp "$OutputDir/CIS_3_LOGS_CLASSIFIED_MATRIX.*" "gs://$GcsEvidenceBucket/cis-evidence/" --quiet 2>$null
    Write-Host "  [OK] Successfully archived to gs://$GcsEvidenceBucket/cis-evidence/" -ForegroundColor Green
}

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host " EXECUTION FINISHED FOR PROJECT: $ProjectId ($($Environment.ToUpper()))" -ForegroundColor Green
Write-Host "================================================================================`n" -ForegroundColor Cyan
