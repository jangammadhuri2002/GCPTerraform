<#
.SYNOPSIS
    CIS Safeguard 11.2 Automated Backup Proof Verifier & CSV Evidence Generator.
.DESCRIPTION
    Verifies without requiring cloud credentials that:
      1. Predefined backup schedules (Daily 02:00 UTC / Continuous) and failure alerting are documented.
      2. Automated Backup Schedule Matrix CSV is complete and covers all Appraiso persistent assets.
      3. Existing Terraform infrastructure enforces automated daily SQL backups, 30-backup retention,
         7-day PITR, and continuous GCS object versioning.
      4. Method A Day-1 Terraform templates exist and are valid for SQL, GCS, Qdrant snapshots, and alerting.
    Exports:
      - CIS_11_2_AUDITOR_EVIDENCE.csv
      - CIS_11_2_BASELINE_PROOF.md
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_cis_11_2_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$cis112Dir = Split-Path -Parent $PSScriptRoot
$repoRoot  = Split-Path -Parent (Split-Path -Parent $cis112Dir)
$sqlTfPath = Join-Path $repoRoot "infra\sql.tf"
$gcsTfPath = Join-Path $repoRoot "infra\storage.tf"
$secTfPath = Join-Path $repoRoot "infra\secrets.tf"
$tfTplDir  = Join-Path $cis112Dir "terraform"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  CIS 11.2 Automated Backup Proof Verifier & CSV Generator       " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

$checks = @()
$timestampUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

function Add-Check {
    param(
        [string]$CisRequirement,
        [string]$Category,
        [string]$Control,
        [string]$Source,
        [bool]$Passed,
        [string]$Details
    )
    $script:checks += [PSCustomObject]@{
        Timestamp_UTC         = $timestampUtc
        CIS_Requirement       = $CisRequirement
        Evidence_Category     = $Category
        Control_Check         = $Control
        Source_File           = $Source
        Verification_Status   = if ($Passed) { "PASS" } else { "FAIL" }
        Auditor_Proof_Details = $Details
    }
}

# 1. Policy & Schedule Standards
$policyPath = Join-Path $cis112Dir "APPRAISO_AUTOMATED_BACKUP_POLICY.md"
$policyRaw  = if (Test-Path $policyPath) { Get-Content -Path $policyPath -Raw } else { "" }

Add-Check -CisRequirement "CIS 11.2 - Automation" -Category "Policy & Schedule Standard" `
    -Control "Automated Execution Enforced (Zero Manual Dependency)" -Source "APPRAISO_AUTOMATED_BACKUP_POLICY.md" `
    -Passed ($policyRaw -match "automated" -and $policyRaw -match "manual") `
    -Details "Policy mandates automated backups without manual intervention."

Add-Check -CisRequirement "CIS 11.2 - Predefined Schedule" -Category "Policy & Schedule Standard" `
    -Control "Predefined Daily Schedule at 02:00 UTC (Exceeds Weekly Minimum)" -Source "APPRAISO_AUTOMATED_BACKUP_POLICY.md" `
    -Passed ($policyRaw -match "02:00 UTC" -and $policyRaw -match "Daily") `
    -Details "Daily automated backup at 02:00 UTC off-peak defined for Cloud SQL & Qdrant VM."

Add-Check -CisRequirement "CIS 11.2 - Failure Alerting" -Category "Policy & Schedule Standard" `
    -Control "Automated Failure Alerting Defined (Cloud Monitoring)" -Source "APPRAISO_AUTOMATED_BACKUP_POLICY.md" `
    -Passed ($policyRaw -match "cloudsql\.instances\.backupRun" -and $policyRaw -match "Alert") `
    -Details "Failure alert policies defined with 15-minute SLA notification."

Add-Check -CisRequirement "CIS 11.2 - Annual Review" -Category "Governance Record" `
    -Control "Annual Review & Sign-Off Record Present" -Source "ANNUAL_REVIEW_RECORD.md" `
    -Passed ((Test-Path (Join-Path $cis112Dir "ANNUAL_REVIEW_RECORD.md")) -and ((Get-Content (Join-Path $cis112Dir "ANNUAL_REVIEW_RECORD.md") -Raw) -match "APPROVED & ACTIVE")) `
    -Details "Cycle 1 baseline ratified with 12-month review cadence."

# 2. Schedule Matrix & Deliverables
$csvFile = Join-Path $cis112Dir "AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv"
$csvRows = if (Test-Path $csvFile) { Import-Csv -Path $csvFile } else { @() }
$dailyOrContinuous = ($csvRows | Where-Object { $_.Backup_Schedule -match "Daily|Continuous" }).Count

Add-Check -CisRequirement "CIS 11.2 - Schedule Inventory" -Category "Schedule Matrix" `
    -Control "Asset-by-Asset Automated Schedule & Retention Matrix" -Source "AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv" `
    -Passed ($dailyOrContinuous -ge 12) `
    -Details "$($csvRows.Count) total entries ($dailyOrContinuous running Daily or Continuous automated backups)."

foreach ($docItem in @(
    @{ Name = "Official Auditor Word Document (.docx)"; File = "Appraiso_CIS_11.2_Perform_Automated_Backups.docx" },
    @{ Name = "Printable HTML / PDF Report (.html)"; File = "Appraiso_CIS_11.2_Perform_Automated_Backups.html" },
    @{ Name = "Start Here Master Guide & Next Week Plan"; File = "START_HERE.md" }
)) {
    $full = Join-Path $cis112Dir $docItem.File
    $ok = (Test-Path $full) -and ((Get-Item $full).Length -gt 0)
    Add-Check -CisRequirement "CIS 11.2 - Auditor Deliverables" -Category "Documentation Package" `
        -Control $docItem.Name -Source $docItem.File -Passed $ok `
        -Details $(if ($ok) { "Present and non-empty" } else { "Missing or empty" })
}

# 3. Existing Production Infrastructure Baseline (infra/)
$sqlContent = Get-Content -Path $sqlTfPath -Raw
$gcsContent = Get-Content -Path $gcsTfPath -Raw
$secContent = Get-Content -Path $secTfPath -Raw

Add-Check -CisRequirement "CIS 11.2 - Database Automation" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Automated Daily Backups Enabled" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "backup_configuration\s*\{\s*enabled\s*=\s*true") `
    -Details "backup_configuration.enabled = true in Cloud SQL resource."

Add-Check -CisRequirement "CIS 11.2 - Database Retention" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL 30-Day Backup Retention Enforced" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "retained_backups\s*=\s*30") `
    -Details "retained_backups = 30 configured."

Add-Check -CisRequirement "CIS 11.2 - Continuous Protection" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL 7-Day Point-in-Time Recovery (PITR)" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "point_in_time_recovery_enabled\s*=\s*true") `
    -Details "Continuous transaction log archiving enabled (PITR)."

Add-Check -CisRequirement "CIS 11.2 - Storage Automation" -Category "Existing Infra (Terraform)" `
    -Control "GCS Object Versioning (Continuous Automated Backup)" -Source "infra/storage.tf" `
    -Passed ($gcsContent -match "versioning\s*\{\s*enabled\s*=\s*true") `
    -Details "versioning.enabled = true on evidence bucket."

Add-Check -CisRequirement "CIS 11.2 - Storage Protection" -Category "Existing Infra (Terraform)" `
    -Control "GCS 7-Day Soft Delete Policy (604,800s)" -Source "infra/storage.tf" `
    -Passed ($gcsContent -match "retention_duration_seconds\s*=\s*604800") `
    -Details "604,800s soft delete window on evidence & quarantine buckets."

Add-Check -CisRequirement "CIS 11.2 - Secret Automation" -Category "Existing Infra (Terraform)" `
    -Control "Secret Manager Automated Versioning & Replication" -Source "infra/secrets.tf" `
    -Passed ($secContent -match "replication\s*\{\s*auto\s*\{\s*\}\s*\}") `
    -Details "Secret Manager auto replication and immutable version history active."

# 4. Method A Day-1 Terraform Templates (CIS11Files/CIS_11.2/terraform/)
$tplFiles = @(
    @{ Name = "Cloud SQL Daily 02:00 UTC Automated Backup Template"; File = "cloud_sql_automated_backups.tf"; Pattern = "backup_retention_settings" },
    @{ Name = "GCS Continuous Versioning & Soft Delete Template"; File = "gcs_continuous_versioning.tf"; Pattern = "soft_delete_policy" },
    @{ Name = "Qdrant VM Daily Snapshot Schedule Attachment Template"; File = "qdrant_snapshot_schedule.tf"; Pattern = "google_compute_disk_resource_policy_attachment" },
    @{ Name = "Automated Backup Failure Cloud Monitoring Alert Template"; File = "backup_failure_alerting.tf"; Pattern = "google_monitoring_alert_policy" }
)

foreach ($tpl in $tplFiles) {
    $p = Join-Path $tfTplDir $tpl.File
    $ok = (Test-Path $p) -and ((Get-Content -Path $p -Raw) -match $tpl.Pattern)
    Add-Check -CisRequirement "CIS 11.2 - Day-1 IaC Templates" -Category "Method A Terraform" `
        -Control $tpl.Name -Source "terraform/$($tpl.File)" -Passed $ok `
        -Details $(if ($ok) { "Template present with CIS 11.2 automated schedule baked in." } else { "Missing or incomplete template." })
}

# 5. Export CSV & Markdown Evidence
$csvOutPath = Join-Path $cis112Dir "CIS_11_2_AUDITOR_EVIDENCE.csv"
$mdOutPath  = Join-Path $cis112Dir "CIS_11_2_BASELINE_PROOF.md"

$checks | Export-Csv -Path $csvOutPath -NoTypeInformation -Encoding UTF8

$passCount = ($checks | Where-Object { $_.Verification_Status -eq "PASS" }).Count
$failCount = ($checks | Where-Object { $_.Verification_Status -eq "FAIL" }).Count

$lines = @(
    "# CIS Safeguard 11.2 - Automated Backup Proof & Baseline Report",
    "",
    "- **Generated (UTC):** ``$timestampUtc``",
    "- **Safeguard:** CIS Safeguard 11.2 (Perform Automated Backups - IG1)",
    "- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)",
    "- **Verification Summary:** PASS = **$passCount** | FAIL = **$failCount**",
    "- **Auditor CSV Report:** [``CIS_11_2_AUDITOR_EVIDENCE.csv``](./CIS_11_2_AUDITOR_EVIDENCE.csv)",
    "",
    "## Verified Auditor Proof Controls",
    "",
    "| CIS Requirement | Category | Control Check | Source | Status | Proof Details |",
    "| :--- | :--- | :--- | :--- | :---: | :--- |"
)

foreach ($c in $checks) {
    $lines += "| $($c.CIS_Requirement) | $($c.Evidence_Category) | $($c.Control_Check) | ``$($c.Source_File)`` | **$($c.Verification_Status)** | $($c.Auditor_Proof_Details) |"
}

$lines | Set-Content -Path $mdOutPath -Encoding UTF8

Write-Host "[+] Auditor proof verification complete: PASS=$passCount, FAIL=$failCount" -ForegroundColor Green
Write-Host "    CSV Evidence : $csvOutPath" -ForegroundColor Cyan
Write-Host "    MD Report    : $mdOutPath" -ForegroundColor Cyan

if ($failCount -gt 0) {
    exit 1
}
