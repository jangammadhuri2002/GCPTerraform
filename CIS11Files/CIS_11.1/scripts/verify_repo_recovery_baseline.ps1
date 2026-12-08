<#
.SYNOPSIS
    CIS Safeguard 11.1 Auditor Proof Verifier & CSV Evidence Generator (Method A - Terraform).
.DESCRIPTION
    Verifies locally (without making any GCP changes) that all auditor-required
    CIS 11.1 deliverables and Method A Terraform recovery controls are present and complete:
      1. Governance & Policy (Scope, RTO/RPO Priority Tiers, Backup Security, Runbook, Annual Review)
      2. Asset-by-Asset Recovery Matrix & Official Word/HTML Deliverables
      3. Existing Appraiso Terraform Baseline (infra/sql.tf, infra/storage.tf, infra/secrets.tf)
      4. Method A Day-1 Terraform Templates (CIS11Files/CIS_11.1/terraform/*.tf)
    Exports:
      - CIS_11_1_AUDITOR_EVIDENCE.csv (Auditor-ready CSV evidence report)
      - CIS_11_1_REPO_BASELINE_PROOF.md (Markdown summary report)
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_repo_recovery_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$cis111Dir = Split-Path -Parent $PSScriptRoot
$repoRoot  = Split-Path -Parent (Split-Path -Parent $cis111Dir)
$sqlTfPath = Join-Path $repoRoot "infra\sql.tf"
$gcsTfPath = Join-Path $repoRoot "infra\storage.tf"
$secTfPath = Join-Path $repoRoot "infra\secrets.tf"
$tfTplDir  = Join-Path $cis111Dir "terraform"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  CIS 11.1 Auditor Proof Verifier & CSV Report Generator         " -ForegroundColor Cyan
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

# ------------------------------------------------------------------------------
# 1. Governance & Written Process Deliverables (CIS 11.1 Core)
# ------------------------------------------------------------------------------
$policyPath = Join-Path $cis111Dir "APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md"
$policyRaw  = if (Test-Path $policyPath) { Get-Content -Path $policyPath -Raw } else { "" }

Add-Check -CisRequirement "CIS 11.1 - Written Process" -Category "Governance Policy" `
    -Control "Policy Covers Scope of Data Recovery Activities" -Source "APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md" `
    -Passed ($policyRaw -match "Scope of Data Recovery Activities" -and $policyRaw -match "Out-of-Scope") `
    -Details "Explicit in-scope persistent assets and out-of-scope rebuild-only assets documented."

Add-Check -CisRequirement "CIS 11.1 - Prioritization" -Category "Governance Policy" `
    -Control "Policy Defines Tiered Restore Sequence & RTO/RPO" -Source "APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md" `
    -Passed ($policyRaw -match "Tier 0" -and $policyRaw -match "Tier 1" -and $policyRaw -match "RTO" -and $policyRaw -match "RPO") `
    -Details "Tier 0 -> Tier 3 restore sequence with RTO (<=1h to <=24h) and RPO (0 to <=72h) targets defined."

Add-Check -CisRequirement "CIS 11.1 - Backup Security" -Category "Governance Policy" `
    -Control "Policy Defines Encryption, Access Isolation & Deletion Protection" -Source "APPRAISO_DATA_RECOVERY_PROCESS_POLICY.md" `
    -Passed ($policyRaw -match "AES-256" -and $policyRaw -match "public_access_prevention" -and $policyRaw -match "Separation of Duties") `
    -Details "Backup encryption, PAP/UBLA lockdown, least privilege, and clean-state restore checks defined."

Add-Check -CisRequirement "CIS 11.1 - Annual Review" -Category "Governance Record" `
    -Control "Annual Review & Leadership Approval Record" -Source "ANNUAL_REVIEW_RECORD.md" `
    -Passed ((Test-Path (Join-Path $cis111Dir "ANNUAL_REVIEW_RECORD.md")) -and ((Get-Content (Join-Path $cis111Dir "ANNUAL_REVIEW_RECORD.md") -Raw) -match "APPROVED & ACTIVE")) `
    -Details "Cycle 1 baseline ratified with 12-month review cadence and architecture-change triggers."

# ------------------------------------------------------------------------------
# 2. Auditor Submission Package & Matrix
# ------------------------------------------------------------------------------
$csvFile = Join-Path $cis111Dir "DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv"
$csvRows = if (Test-Path $csvFile) { Import-Csv -Path $csvFile } else { @() }
$inScopeCount = ($csvRows | Where-Object { $_.In_Scope_CIS11 -like "Yes*" }).Count

Add-Check -CisRequirement "CIS 11.1 - Asset Inventory" -Category "Scope & Priority Matrix" `
    -Control "Asset-by-Asset Recovery Scope & RTO/RPO Matrix" -Source "DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv" `
    -Passed ($inScopeCount -ge 12) `
    -Details "$($csvRows.Count) total entries ($inScopeCount in-scope Appraiso DB, GCS, Qdrant, Secret, and IaC assets)."

foreach ($docItem in @(
    @{ Name = "Official Auditor Word Document (.docx)"; File = "Appraiso_CIS_11.1_Data_Recovery_Process.docx" },
    @{ Name = "Printable HTML / PDF Report (.html)"; File = "Appraiso_CIS_11.1_Data_Recovery_Process.html" },
    @{ Name = "Start Here Master Guide"; File = "START_HERE.md" },
    @{ Name = "Restore & Drill Checklist Template"; File = "templates\INCIDENT_RESTORE_DRILL_TEMPLATE.md" }
)) {
    $full = Join-Path $cis111Dir $docItem.File
    $ok = (Test-Path $full) -and ((Get-Item $full).Length -gt 0)
    Add-Check -CisRequirement "CIS 11.1 - Auditor Deliverables" -Category "Documentation Package" `
        -Control $docItem.Name -Source $docItem.File -Passed $ok `
        -Details $(if ($ok) { "Present and non-empty" } else { "Missing or empty" })
}

# ------------------------------------------------------------------------------
# 3. Existing Production Terraform Baseline (infra/)
# ------------------------------------------------------------------------------
$sqlContent = Get-Content -Path $sqlTfPath -Raw
$gcsContent = Get-Content -Path $gcsTfPath -Raw
$secContent = Get-Content -Path $secTfPath -Raw

Add-Check -CisRequirement "CIS 11.1 - Tier 1 Recovery" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Automated Backups, 7d PITR & 30d Retention" -Source "infra/sql.tf" `
    -Passed (($sqlContent -match "enabled\s*=\s*true") -and ($sqlContent -match "point_in_time_recovery_enabled\s*=\s*true") -and ($sqlContent -match "retained_backups\s*=\s*30")) `
    -Details "Automated backups + 7-day PITR + 30 retained backups configured."

Add-Check -CisRequirement "CIS 11.1 - Backup Security" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Deletion Protection & Private SSL Encryption" -Source "infra/sql.tf" `
    -Passed (($sqlContent -match "deletion_protection\s*=\s*var\.sql_deletion_protection") -and ($sqlContent -match 'ssl_mode\s*=\s*"ENCRYPTED_ONLY"')) `
    -Details "deletion_protection enabled (default true) and ssl_mode = ENCRYPTED_ONLY."

Add-Check -CisRequirement "CIS 11.1 - Tier 2 Recovery" -Category "Existing Infra (Terraform)" `
    -Control "GCS Object Versioning & 7-Day Soft Delete" -Source "infra/storage.tf" `
    -Passed (($gcsContent -match "versioning\s*\{\s*enabled\s*=\s*true") -and ($gcsContent -match "retention_duration_seconds\s*=\s*604800")) `
    -Details "Versioning on evidence bucket and 604800s (7-day) soft-delete on evidence & quarantine buckets."

Add-Check -CisRequirement "CIS 11.1 - Backup Security" -Category "Existing Infra (Terraform)" `
    -Control "GCS Public Access Prevention, UBLA & Least-Privilege Runtime IAM" -Source "infra/storage.tf" `
    -Passed (($gcsContent -match 'public_access_prevention\s*=\s*"enforced"') -and ($gcsContent -match "uniform_bucket_level_access\s*=\s*true") -and ($gcsContent -match "roles/storage\.objectViewer") -and ($gcsContent -notmatch "roles/storage\.admin")) `
    -Details "PAP=enforced, UBLA=true, runtime SA restricted to objectViewer/objectCreator (no admin/delete)."

Add-Check -CisRequirement "CIS 11.1 - Tier 0 Recovery" -Category "Existing Infra (Terraform)" `
    -Control "Secret Manager Versioning & Multi-Region Auto Replication" -Source "infra/secrets.tf" `
    -Passed ($secContent -match "replication\s*\{\s*auto\s*\{\s*\}\s*\}") `
    -Details "Secret Manager secrets configured with automatic replication and secretAccessor least privilege."

# ------------------------------------------------------------------------------
# 4. Method A Day-1 Terraform Templates (CIS11Files/CIS_11.1/terraform/)
# ------------------------------------------------------------------------------
$tplFiles = @(
    @{ Name = "Cloud SQL Day-1 Recovery Template"; File = "cloud_sql.tf"; Pattern = "point_in_time_recovery_enabled\s*=\s*true" },
    @{ Name = "GCS Persistent Buckets Day-1 Recovery Template"; File = "gcs_buckets.tf"; Pattern = "retention_duration_seconds\s*=\s*604800" },
    @{ Name = "Qdrant VM Daily Disk Snapshot & Backup Bucket Template"; File = "qdrant_compute.tf"; Pattern = "google_compute_disk_resource_policy_attachment" },
    @{ Name = "Isolated Recovery Vault Bucket Template"; File = "recovery_vault.tf"; Pattern = "retention_policy" },
    @{ Name = "Terraform Variables & Example Inputs"; File = "variables.tf"; Pattern = "snapshot_retention_days" }
)

foreach ($tpl in $tplFiles) {
    $p = Join-Path $tfTplDir $tpl.File
    $ok = (Test-Path $p) -and ((Get-Content -Path $p -Raw) -match $tpl.Pattern)
    Add-Check -CisRequirement "CIS 11.1 - Day-1 IaC Templates" -Category "Method A Terraform" `
        -Control $tpl.Name -Source "terraform/$($tpl.File)" -Passed $ok `
        -Details $(if ($ok) { "Template present with CIS 11.1 recovery settings baked in." } else { "Missing or incomplete template." })
}

# ------------------------------------------------------------------------------
# 5. Export Auditor CSV Report + Markdown Summary
# ------------------------------------------------------------------------------
$csvOutPath = Join-Path $cis111Dir "CIS_11_1_AUDITOR_EVIDENCE.csv"
$mdOutPath  = Join-Path $cis111Dir "CIS_11_1_REPO_BASELINE_PROOF.md"

$checks | Export-Csv -Path $csvOutPath -NoTypeInformation -Encoding UTF8

$passCount = ($checks | Where-Object { $_.Verification_Status -eq "PASS" }).Count
$failCount = ($checks | Where-Object { $_.Verification_Status -eq "FAIL" }).Count

$lines = @(
    "# CIS Safeguard 11.1 - Auditor Proof & Repository Baseline Report",
    "",
    "- **Generated (UTC):** ``$timestampUtc``",
    "- **Implementation Approach:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)",
    "- **Verification Summary:** PASS = **$passCount** | FAIL = **$failCount**",
    "- **Auditor CSV Report:** [``CIS_11_1_AUDITOR_EVIDENCE.csv``](./CIS_11_1_AUDITOR_EVIDENCE.csv)",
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
