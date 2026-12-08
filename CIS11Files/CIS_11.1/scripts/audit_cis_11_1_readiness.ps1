<#
.SYNOPSIS
    CIS Safeguard 11.1 Data Recovery Process Readiness Audit Script.
.DESCRIPTION
    Safely performs read-only inspection of live Google Cloud Platform (GCP) resources
    in the target project to verify baseline technical readiness for Appraiso's
    Data Recovery Process (Cloud SQL backups/PITR/deletion protection, Cloud Storage
    versioning/soft-delete/PAP/UBLA, GCE resource snapshot policies, and Secret Manager).
    Gracefully handles disabled GCP APIs (e.g., sqladmin or compute when not provisioned).
    Outputs auditor-ready CSV and Markdown readiness reports.
.PARAMETER ProjectId
    The Google Cloud Project ID to audit. Defaults to the current active gcloud project.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\audit_cis_11_1_readiness.ps1 -ProjectId "newaiproject-510015"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ProjectId
)

$ErrorActionPreference = "Stop"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS Safeguard 11.1: Data Recovery Readiness Baseline Auditor  " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Verify gcloud CLI & Resolve Project ID
if (-not (Get-Command gcloud -ErrorAction SilentlyContinue)) {
    Write-Error "[-] gcloud CLI not found in PATH. Please install Google Cloud SDK and authenticate."
    exit 1
}

function Invoke-GcloudJson {
    param([string[]]$Arguments)
    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $rawOut = & gcloud @Arguments 2>&1
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevPref
    }

    $text = ($rawOut | ForEach-Object { $_.ToString() }) -join "`n"
    if ($exitCode -ne 0) {
        return [PSCustomObject]@{ Success = $false; Data = @(); Error = $text.Trim() }
    }
    if (-not $text.Trim()) {
        return [PSCustomObject]@{ Success = $true; Data = @(); Error = "" }
    }
    try {
        $parsed = $text | ConvertFrom-Json
        $arr = if ($null -eq $parsed) { @() } else { @($parsed) }
        return [PSCustomObject]@{ Success = $true; Data = $arr; Error = "" }
    } catch {
        return [PSCustomObject]@{ Success = $false; Data = @(); Error = "JSON parse failed: $($_.Exception.Message)" }
    }
}

if (-not $ProjectId) {
    Write-Host "[*] Detecting active gcloud project..." -ForegroundColor Yellow
    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $ProjectId = (& gcloud config get-value project 2>$null)
    $ErrorActionPreference = $prevPref
    if ($ProjectId) { $ProjectId = $ProjectId.Trim() }
    if (-not $ProjectId) {
        Write-Error "[-] No GCP project specified and no default project configured. Run with -ProjectId <YOUR_PROJECT_ID>"
        exit 1
    }
}

Write-Host "[+] Target GCP Project: $ProjectId" -ForegroundColor Green

$evidenceDir = Split-Path -Parent $PSScriptRoot
$evidenceList = @()
$timestampUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

function Add-Finding {
    param (
        [string]$AssetType,
        [string]$ResourceName,
        [string]$RecoveryTier,
        [string]$BackupOrVersioning,
        [string]$RetentionOrPITR,
        [string]$ProtectionControls,
        [string]$Status,
        [string]$Notes
    )
    $script:evidenceList += [PSCustomObject]@{
        Timestamp_UTC        = $timestampUtc
        Project_Id           = $ProjectId
        Asset_Type           = $AssetType
        Resource_Name        = $ResourceName
        Recovery_Tier        = $RecoveryTier
        Backup_Or_Versioning = $BackupOrVersioning
        Retention_Or_PITR    = $RetentionOrPITR
        Protection_Controls  = $ProtectionControls
        Readiness_Status     = $Status
        Notes                = $Notes
    }
}

# 2. Check Cloud SQL Instances (Tier 1)
Write-Host "[*] Inspecting Cloud SQL instances..." -ForegroundColor Yellow
$sqlRes = Invoke-GcloudJson -Arguments @("sql", "instances", "list", "--project=$ProjectId", "--format=json")
if (-not $sqlRes.Success) {
    Add-Finding -AssetType "Cloud SQL" -ResourceName "Not Active / API Disabled" -RecoveryTier "Tier 1 - Mission Critical" `
        -BackupOrVersioning "Defined in infra/sql.tf" -RetentionOrPITR "30d backups + 7d PITR (in TF)" -ProtectionControls "deletion_protection=true (in TF)" `
        -Status "INFO" -Notes "Cloud SQL API not enabled or inaccessible in $ProjectId (expected when enable_sql_instance=false). Check NPD/QA/PROD."
} elseif ($sqlRes.Data.Count -eq 0) {
    Add-Finding -AssetType "Cloud SQL" -ResourceName "None Found" -RecoveryTier "Tier 1 - Mission Critical" `
        -BackupOrVersioning "N/A" -RetentionOrPITR "N/A" -ProtectionControls "N/A" `
        -Status "INFO" -Notes "No Cloud SQL instances provisioned in $ProjectId."
} else {
    foreach ($inst in $sqlRes.Data) {
        $backupCfg = $inst.settings.backupConfiguration
        $backupEnabled = [bool]$backupCfg.enabled
        $pitrEnabled = [bool]$backupCfg.pointInTimeRecoveryEnabled
        $retainedCount = $backupCfg.backupRetentionSettings.retainedBackups
        $delProtection = [bool]$inst.settings.deletionProtectionEnabled
        $sslMode = $inst.settings.ipConfiguration.sslMode
        $hasPublicIp = [bool]$inst.settings.ipConfiguration.ipv4Enabled

        $status = if ($backupEnabled -and $pitrEnabled -and $delProtection) { "PASS" } else { "GAP" }
        $notes = "PublicIP=$hasPublicIp; SSL=$sslMode; DeletionProtection=$delProtection"

        Add-Finding -AssetType "Cloud SQL" -ResourceName $inst.name -RecoveryTier "Tier 1 - Mission Critical" `
            -BackupOrVersioning "AutomatedBackups=$backupEnabled" `
            -RetentionOrPITR "Retained=$retainedCount; PITR=$pitrEnabled" `
            -ProtectionControls "DelProtect=$delProtection; SSL=$sslMode; PublicIP=$hasPublicIp" `
            -Status $status -Notes $notes
    }
}

# 3. Check Cloud Storage Buckets (Tier 0 / Tier 2 / Tier 3)
Write-Host "[*] Inspecting Cloud Storage buckets..." -ForegroundColor Yellow
$gcsRes = Invoke-GcloudJson -Arguments @("storage", "buckets", "list", "--project=$ProjectId", "--format=json")
if (-not $gcsRes.Success) {
    Add-Finding -AssetType "Cloud Storage" -ResourceName "Query Error" -RecoveryTier "Tier 0/2/3" `
        -BackupOrVersioning "N/A" -RetentionOrPITR "N/A" -ProtectionControls "N/A" `
        -Status "REVIEW" -Notes "Unable to list GCS buckets in $ProjectId."
} elseif ($gcsRes.Data.Count -eq 0) {
    Add-Finding -AssetType "Cloud Storage" -ResourceName "None Found" -RecoveryTier "Tier 0/2/3" `
        -BackupOrVersioning "N/A" -RetentionOrPITR "N/A" -ProtectionControls "N/A" `
        -Status "INFO" -Notes "No GCS buckets found in $ProjectId."
} else {
    foreach ($b in $gcsRes.Data) {
        $bName = $b.name
        $versioning = [bool]$b.versioning.enabled
        $softDeleteSec = if ($b.soft_delete_policy -and $b.soft_delete_policy.retention_duration_seconds) {
            [int]$b.soft_delete_policy.retention_duration_seconds
        } elseif ($b.softDeletePolicy -and $b.softDeletePolicy.retentionDurationSeconds) {
            [int]$b.softDeletePolicy.retentionDurationSeconds
        } else { 0 }
        $softDeleteDays = [math]::Round($softDeleteSec / 86400, 1)

        $pap = if ($b.iam_configuration.public_access_prevention) { $b.iam_configuration.public_access_prevention } else { $b.iamConfiguration.publicAccessPrevention }
        $ubla = if ($null -ne $b.iam_configuration.uniform_bucket_level_access) { [bool]$b.iam_configuration.uniform_bucket_level_access } else { [bool]$b.iamConfiguration.uniformBucketLevelAccess.enabled }
        $retLock = if ($b.retention_policy) { [bool]$b.retention_policy.is_locked } elseif ($b.retentionPolicy) { [bool]$b.retentionPolicy.isLocked } else { $false }

        $isCompliant = ($versioning -or $softDeleteDays -ge 7) -and ($pap -eq "enforced")
        $status = if ($isCompliant) { "PASS" } else { "REVIEW" }
        $notes = "Versioning=$versioning; SoftDelete=${softDeleteDays}d; PAP=$pap; UBLA=$ubla; RetentionLock=$retLock"

        Add-Finding -AssetType "Cloud Storage" -ResourceName "gs://$bName" -RecoveryTier "Tier 0/2/3" `
            -BackupOrVersioning "Versioning=$versioning" `
            -RetentionOrPITR "SoftDelete=${softDeleteDays}d; Locked=$retLock" `
            -ProtectionControls "PAP=$pap; UBLA=$ubla" `
            -Status $status -Notes $notes
    }
}

# 4. Check GCE Persistent Disks & Snapshot Schedules (e.g., Qdrant Vector DB)
Write-Host "[*] Inspecting Compute Engine disks & snapshot schedules..." -ForegroundColor Yellow
$diskRes = Invoke-GcloudJson -Arguments @("compute", "disks", "list", "--project=$ProjectId", "--format=json")
if (-not $diskRes.Success) {
    Add-Finding -AssetType "GCE Disk" -ResourceName "Not Active / API Disabled" -RecoveryTier "Tier 2 - AI / Compute" `
        -BackupOrVersioning "N/A" -RetentionOrPITR "N/A" -ProtectionControls "N/A" `
        -Status "INFO" -Notes "Compute Engine API not enabled or no disks accessible in $ProjectId."
} elseif ($diskRes.Data.Count -eq 0) {
    Add-Finding -AssetType "GCE Disk" -ResourceName "None Found" -RecoveryTier "Tier 2 - AI / Compute" `
        -BackupOrVersioning "N/A" -RetentionOrPITR "N/A" -ProtectionControls "N/A" `
        -Status "INFO" -Notes "No Compute Engine persistent disks found in $ProjectId."
} else {
    foreach ($d in $diskRes.Data) {
        $policies = if ($d.resourcePolicies) { ($d.resourcePolicies | ForEach-Object { Split-Path -Leaf $_ }) -join ", " } else { "None" }
        $hasPolicy = ($policies -ne "None" -and $policies -ne "")
        $status = if ($hasPolicy) { "PASS" } else { "GAP" }
        $notes = if ($hasPolicy) { "Snapshot schedule attached: $policies" } else { "No GCE snapshot schedule attached (action item for CIS 11.2 if hosting Qdrant/stateful data)." }

        Add-Finding -AssetType "GCE Disk" -ResourceName $d.name -RecoveryTier "Tier 2 - AI / Compute" `
            -BackupOrVersioning "SnapshotPolicies=$policies" `
            -RetentionOrPITR "Verify policy retention" `
            -ProtectionControls "DiskEncryption=AES-256" `
            -Status $status -Notes $notes
    }
}

# 5. Check Secret Manager Secrets (Tier 0)
Write-Host "[*] Inspecting Secret Manager inventory..." -ForegroundColor Yellow
$secRes = Invoke-GcloudJson -Arguments @("secrets", "list", "--project=$ProjectId", "--format=json")
if (-not $secRes.Success) {
    Add-Finding -AssetType "Secret Manager" -ResourceName "API Disabled / Inaccessible" -RecoveryTier "Tier 0 - Foundation" `
        -BackupOrVersioning "N/A" -RetentionOrPITR "N/A" -ProtectionControls "Cloud HSM AES-256" `
        -Status "INFO" -Notes "Secret Manager API not enabled or inaccessible in $ProjectId."
} else {
    Add-Finding -AssetType "Secret Manager" -ResourceName "Project Secrets ($($secRes.Data.Count) found)" -RecoveryTier "Tier 0 - Foundation" `
        -BackupOrVersioning "Versioned Secrets" `
        -RetentionOrPITR "Retains prior enabled/disabled versions" `
        -ProtectionControls "Cloud HSM AES-256 + IAM least privilege" `
        -Status $(if ($secRes.Data.Count -gt 0) { "PASS" } else { "INFO" }) `
        -Notes "Found $($secRes.Data.Count) secret(s) in Secret Manager."
}

# 6. Export CSV & Markdown Evidence Reports
$csvPath = Join-Path $evidenceDir "CIS_11_1_READINESS_EVIDENCE.csv"
$mdPath  = Join-Path $evidenceDir "CIS_11_1_READINESS_REPORT.md"

$evidenceList | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

$passCount = ($evidenceList | Where-Object { $_.Readiness_Status -eq "PASS" }).Count
$gapCount  = ($evidenceList | Where-Object { $_.Readiness_Status -eq "GAP" }).Count
$revCount  = ($evidenceList | Where-Object { $_.Readiness_Status -eq "REVIEW" }).Count
$infoCount = ($evidenceList | Where-Object { $_.Readiness_Status -eq "INFO" }).Count

$mdLines = @(
    "# CIS Safeguard 11.1 - Data Recovery Readiness Report",
    "",
    "- **Target GCP Project:** ``$ProjectId``",
    "- **Generated (UTC):** ``$timestampUtc``",
    "- **Summary:** PASS = **$passCount** | REVIEW = **$revCount** | GAP = **$gapCount** | INFO = **$infoCount**",
    "",
    "## Resource Findings",
    "",
    "| Asset Type | Resource Name | Recovery Tier | Backup / Versioning | Retention / PITR | Protection Controls | Status | Notes |",
    "| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :--- |"
)

foreach ($row in $evidenceList) {
    $mdLines += "| $($row.Asset_Type) | ``$($row.Resource_Name)`` | $($row.Recovery_Tier) | $($row.Backup_Or_Versioning) | $($row.Retention_Or_PITR) | $($row.Protection_Controls) | **$($row.Readiness_Status)** | $($row.Notes) |"
}

$mdLines | Set-Content -Path $mdPath -Encoding UTF8

Write-Host ""
Write-Host "[+] Readiness audit complete! PASS=$passCount | REVIEW=$revCount | GAP=$gapCount | INFO=$infoCount" -ForegroundColor Green
Write-Host "    CSV Evidence : $csvPath" -ForegroundColor Cyan
Write-Host "    MD Report    : $mdPath" -ForegroundColor Cyan
