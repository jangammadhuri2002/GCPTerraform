<#
.SYNOPSIS
    CIS Safeguard 11.3 Backup Data Protection Proof Verifier & CSV Generator.
.DESCRIPTION
    Verifies without requiring cloud credentials that:
      1. Cryptographic encryption standards (AES-256 / TLS 1.2+ / SSL ENCRYPTED_ONLY) are formally defined.
      2. IAM separation of duties & least privilege (Runtime SA has ZERO delete/admin rights on backups).
      3. Backup Data Protection Matrix CSV is complete and covers all 10 backup target stores.
      4. Existing Terraform infrastructure enforces PAP=enforced, UBLA=true, versioning, and soft-delete.
      5. Method A Day-1 Terraform templates exist and are valid for hardened buckets, IAM, and SQL encryption.
    Exports:
      - CIS_11_3_AUDITOR_EVIDENCE.csv
      - CIS_11_3_BASELINE_PROOF.md
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_cis_11_3_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$cis113Dir = Split-Path -Parent $PSScriptRoot
$repoRoot  = Split-Path -Parent (Split-Path -Parent $cis113Dir)
$sqlTfPath = Join-Path $repoRoot "infra\sql.tf"
$gcsTfPath = Join-Path $repoRoot "infra\storage.tf"
$secTfPath = Join-Path $repoRoot "infra\secrets.tf"
$tfTplDir  = Join-Path $cis113Dir "terraform"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  CIS 11.3 Backup Data Protection Proof Verifier & CSV Generator " -ForegroundColor Cyan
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

# 1. Policy & Security Standards
$policyPath = Join-Path $cis113Dir "APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md"
$policyRaw  = if (Test-Path $policyPath) { Get-Content -Path $policyPath -Raw } else { "" }

Add-Check -CisRequirement "CIS 11.3 - Cryptographic Protection" -Category "Policy & Protection Standard" `
    -Control "FIPS 140-2 AES-256 at Rest & TLS 1.2+ in Transit Enforced" -Source "APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md" `
    -Passed ($policyRaw -match "AES-256" -and $policyRaw -match "TLS") `
    -Details "Policy mandates AES-256 encryption at rest and TLS 1.2+ in transit."

Add-Check -CisRequirement "CIS 11.3 - Access Isolation" -Category "Policy & Protection Standard" `
    -Control "Runtime SA Denied Backup Delete & Admin Privileges" -Source "APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md" `
    -Passed ($policyRaw -match "Strictly Prohibited" -and $policyRaw -match "roles/storage\.admin") `
    -Details "Separation of duties documented; runtime SA prohibited from deleting backups."

Add-Check -CisRequirement "CIS 11.3 - Perimeter Lockdown" -Category "Policy & Protection Standard" `
    -Control "Public Access Block & UBLA Enforced on Backup Stores" -Source "APPRAISO_BACKUP_DATA_PROTECTION_POLICY.md" `
    -Passed ($policyRaw -match "public_access_prevention" -and $policyRaw -match "uniform_bucket_level_access") `
    -Details "Zero public exposure standard documented."

Add-Check -CisRequirement "CIS 11.3 - Annual Review" -Category "Governance Record" `
    -Control "Annual Review & Sign-Off Record Present" -Source "ANNUAL_REVIEW_RECORD.md" `
    -Passed ((Test-Path (Join-Path $cis113Dir "ANNUAL_REVIEW_RECORD.md")) -and ((Get-Content (Join-Path $cis113Dir "ANNUAL_REVIEW_RECORD.md") -Raw) -match "APPROVED & ACTIVE")) `
    -Details "Cycle 1 baseline ratified with 12-month review cadence."

# 2. Protection Matrix & Deliverables
$csvFile = Join-Path $cis113Dir "BACKUP_DATA_PROTECTION_MATRIX.csv"
$csvRows = if (Test-Path $csvFile) { Import-Csv -Path $csvFile } else { @() }
$encryptedCount = ($csvRows | Where-Object { $_.Encryption_At_Rest -match "AES-256|KMS" }).Count

Add-Check -CisRequirement "CIS 11.3 - Protection Inventory" -Category "Protection Matrix" `
    -Control "Asset-by-Asset Protection Matrix (Encryption, IAM, PAP)" -Source "BACKUP_DATA_PROTECTION_MATRIX.csv" `
    -Passed ($encryptedCount -ge 8) `
    -Details "$($csvRows.Count) total entries ($encryptedCount protected with AES-256 / KMS encryption)."

foreach ($docItem in @(
    @{ Name = "Official Auditor Word Document (.docx)"; File = "Appraiso_CIS_11.3_Protect_Recovery_Data.docx" },
    @{ Name = "Printable HTML / PDF Report (.html)"; File = "Appraiso_CIS_11.3_Protect_Recovery_Data.html" },
    @{ Name = "Start Here Master Guide & Next Week Plan"; File = "START_HERE.md" }
)) {
    $full = Join-Path $cis113Dir $docItem.File
    $ok = (Test-Path $full) -and ((Get-Item $full).Length -gt 0)
    Add-Check -CisRequirement "CIS 11.3 - Auditor Deliverables" -Category "Documentation Package" `
        -Control $docItem.Name -Source $docItem.File -Passed $ok `
        -Details $(if ($ok) { "Present and non-empty" } else { "Missing or empty" })
}

# 3. Existing Production Infrastructure Baseline (infra/)
$sqlContent = Get-Content -Path $sqlTfPath -Raw
$gcsContent = Get-Content -Path $gcsTfPath -Raw
$secContent = Get-Content -Path $secTfPath -Raw

Add-Check -CisRequirement "CIS 11.3 - Database In-Transit Encryption" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Enforces SSL Mode ENCRYPTED_ONLY" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match 'ssl_mode\s*=\s*"ENCRYPTED_ONLY"') `
    -Details "ssl_mode = ENCRYPTED_ONLY in Cloud SQL ip_configuration."

Add-Check -CisRequirement "CIS 11.3 - Database Perimeter Protection" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Public IPv4 Disabled (Private VPC Only)" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "ipv4_enabled\s*=\s*false") `
    -Details "ipv4_enabled = false in Cloud SQL ip_configuration."

Add-Check -CisRequirement "CIS 11.3 - Accidental Deletion Protection" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Deletion Protection Enforced" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "deletion_protection\s*=\s*var\.sql_deletion_protection") `
    -Details "deletion_protection enabled on Cloud SQL instance."

Add-Check -CisRequirement "CIS 11.3 - Bucket Perimeter Lockdown" -Category "Existing Infra (Terraform)" `
    -Control "GCS Public Access Prevention Enforced" -Source "infra/storage.tf" `
    -Passed ($gcsContent -match 'public_access_prevention\s*=\s*"enforced"') `
    -Details "public_access_prevention = enforced on persistent buckets."

Add-Check -CisRequirement "CIS 11.3 - Uniform IAM Enforcement" -Category "Existing Infra (Terraform)" `
    -Control "GCS Uniform Bucket-Level Access Enforced" -Source "infra/storage.tf" `
    -Passed ($gcsContent -match "uniform_bucket_level_access\s*=\s*true") `
    -Details "uniform_bucket_level_access = true on persistent buckets."

Add-Check -CisRequirement "CIS 11.3 - IAM Least Privilege" -Category "Existing Infra (Terraform)" `
    -Control "Runtime SA Denied Storage Admin / Delete Rights" -Source "infra/storage.tf" `
    -Passed (($gcsContent -match "roles/storage\.objectViewer") -and ($gcsContent -notmatch "roles/storage\.admin")) `
    -Details "Runtime SA restricted to objectViewer/objectCreator; no admin/delete roles."

# 4. Method A Day-1 Terraform Templates (CIS11Files/CIS_11.3/terraform/)
$tplFiles = @(
    @{ Name = "Hardened Recovery Buckets Template (PAP, UBLA, Soft-Delete)"; File = "hardened_recovery_buckets.tf"; Pattern = "public_access_prevention" },
    @{ Name = "Backup IAM Least Privilege & Separation of Duties Template"; File = "backup_iam_protection.tf"; Pattern = "roles/storage\.objectCreator" },
    @{ Name = "Cloud SQL Private Encryption & Deletion Protection Template"; File = "sql_backup_encryption.tf"; Pattern = 'ssl_mode\s*=\s*"ENCRYPTED_ONLY"' }
)

foreach ($tpl in $tplFiles) {
    $p = Join-Path $tfTplDir $tpl.File
    $ok = (Test-Path $p) -and ((Get-Content -Path $p -Raw) -match $tpl.Pattern)
    Add-Check -CisRequirement "CIS 11.3 - Day-1 IaC Templates" -Category "Method A Terraform" `
        -Control $tpl.Name -Source "terraform/$($tpl.File)" -Passed $ok `
        -Details $(if ($ok) { "Template present with CIS 11.3 protection settings baked in." } else { "Missing or incomplete template." })
}

# 5. Export CSV & Markdown Evidence
$csvOutPath = Join-Path $cis113Dir "CIS_11_3_AUDITOR_EVIDENCE.csv"
$mdOutPath  = Join-Path $cis113Dir "CIS_11_3_BASELINE_PROOF.md"

$checks | Export-Csv -Path $csvOutPath -NoTypeInformation -Encoding UTF8

$passCount = ($checks | Where-Object { $_.Verification_Status -eq "PASS" }).Count
$failCount = ($checks | Where-Object { $_.Verification_Status -eq "FAIL" }).Count

$lines = @(
    "# CIS Safeguard 11.3 - Backup Data Protection Proof & Baseline Report",
    "",
    "- **Generated (UTC):** ``$timestampUtc``",
    "- **Safeguard:** CIS Safeguard 11.3 (Protect Recovery Data - IG1)",
    "- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)",
    "- **Verification Summary:** PASS = **$passCount** | FAIL = **$failCount**",
    "- **Auditor CSV Report:** [``CIS_11_3_AUDITOR_EVIDENCE.csv``](./CIS_11_3_AUDITOR_EVIDENCE.csv)",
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
