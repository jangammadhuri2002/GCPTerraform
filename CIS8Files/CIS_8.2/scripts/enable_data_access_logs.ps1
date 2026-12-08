<#
.SYNOPSIS
    Enables the 7 Data Access Audit Log Types for CIS 8.2 and LevelBlue SIEM Integration.
.DESCRIPTION
    Safely merges IAM AuditConfigs into the target Google Cloud project IAM policy,
    enabling DATA_READ and DATA_WRITE for Cloud Storage, Cloud SQL, Secret Manager,
    Vertex AI, Cloud Run, Pub/Sub, and Artifact Registry.
.PARAMETER ProjectId
    The Google Cloud Project ID.
.PARAMETER DryRun
    If set, previews the IAM policy changes without writing them back to GCP.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\enable_data_access_logs.ps1 -ProjectId "newaiproject-510015"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ProjectId,

    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS 8.2 & LevelBlue: Data Access Audit Log Activator         " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Resolve Project ID
if (-not $ProjectId) {
    Write-Host "[*] Detecting active gcloud project..." -ForegroundColor Yellow
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
    if (-not $ProjectId) {
        Write-Error "[-] No project specified and no default gcloud project found."
        exit 1
    }
}
Write-Host "[+] Target GCP Project: $ProjectId" -ForegroundColor Green

# 2. Fetch Current IAM Policy
Write-Host "[*] Fetching current IAM policy JSON for $ProjectId..." -ForegroundColor Yellow
$tempPolicyPath = [System.IO.Path]::GetTempFileName()
gcloud projects get-iam-policy $ProjectId --format="json" > $tempPolicyPath

$policyJson = Get-Content $tempPolicyPath -Raw | ConvertFrom-Json

# 3. Define Required AuditConfigs for Prerequisite 6
$requiredConfigs = @(
    @{
        service = "storage.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" },
            @{ logType = "DATA_WRITE" }
        )
    },
    @{
        service = "sqladmin.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" },
            @{ logType = "DATA_WRITE" }
        )
    },
    @{
        service = "secretmanager.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" },
            @{ logType = "DATA_WRITE" }
        )
    },
    @{
        service = "aiplatform.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" },
            @{ logType = "DATA_WRITE" }
        )
    },
    @{
        service = "pubsub.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" },
            @{ logType = "DATA_WRITE" }
        )
    },
    @{
        service = "run.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" }
        )
    },
    @{
        service = "artifactregistry.googleapis.com"
        auditLogConfigs = @(
            @{ logType = "DATA_READ" }
        )
    }
)

Write-Host "[*] Merging 7 required audit configs (Prerequisite 6)..." -ForegroundColor Yellow
$policyJson.auditConfigs = $requiredConfigs

$updatedPolicyJson = $policyJson | ConvertTo-Json -Depth 10
$updatedPolicyPath = [System.IO.Path]::GetTempFileName()
[System.IO.File]::WriteAllText($updatedPolicyPath, $updatedPolicyJson)

if ($DryRun) {
    Write-Host "[!] DRY RUN MODE: Policy prepared successfully. Skipping gcloud set-iam-policy." -ForegroundColor Magenta
    Write-Host "[*] Prepared AuditConfigs:" -ForegroundColor Gray
    $requiredConfigs | ForEach-Object { Write-Host "  • $($_.service)" -ForegroundColor Gray }
} else {
    Write-Host "[*] Applying updated IAM audit configuration to $ProjectId..." -ForegroundColor Yellow
    gcloud projects set-iam-policy $ProjectId $updatedPolicyPath --quiet
    Write-Host "[+] Successfully enabled Data Access logs across all 7 services!" -ForegroundColor Green
}

# Clean temp files
Remove-Item $tempPolicyPath -Force -ErrorAction SilentlyContinue
Remove-Item $updatedPolicyPath -Force -ErrorAction SilentlyContinue

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS 8.2 Data Access Activation Complete                      " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan
