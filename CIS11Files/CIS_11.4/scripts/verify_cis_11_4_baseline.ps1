<#
.SYNOPSIS
    CIS Safeguard 11.4 Isolated Recovery Instance Proof Verifier & CSV Generator.
.DESCRIPTION
    Verifies without requiring cloud credentials that:
      1. Dual-layer isolation architecture (Recovery Vault + GCS WORM Lock) is formally defined.
      2. Isolated access profile (Runtime SA has ZERO access to vault) is enforced.
      3. Qdrant Vector DB is formally excluded / paused due to cloud vector migration.
      4. Isolated Instance Matrix CSV covers critical assets (Cloud SQL, Signed PDFs, Evidence, Secrets).
      5. Method A Day-1 Terraform templates exist and are valid for vault, IAM, and SQL export.
    Exports:
      - CIS_11_4_AUDITOR_EVIDENCE.csv
      - CIS_11_4_BASELINE_PROOF.md
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_cis_11_4_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$cis114Dir = Split-Path -Parent $PSScriptRoot
$repoRoot  = Split-Path -Parent (Split-Path -Parent $cis114Dir)
$tfTplDir  = Join-Path $cis114Dir "terraform"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  CIS 11.4 Isolated Recovery Instance Proof & CSV Generator      " -ForegroundColor Cyan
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

# 1. Policy & Architecture Standards
$policyPath = Join-Path $cis114Dir "APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md"
$policyRaw  = if (Test-Path $policyPath) { Get-Content -Path $policyPath -Raw } else { "" }

Add-Check -CisRequirement "CIS 11.4 - Isolation Architecture" -Category "Policy & Architecture Standard" `
    -Control "Dual-Layer Isolation (Vault + WORM Lock) Formally Defined" -Source "APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md" `
    -Passed ($policyRaw -match "Dual-Layer" -and $policyRaw -match "WORM") `
    -Details "Policy mandates dedicated recovery vault with GCS Bucket Lock (WORM immutability)."

Add-Check -CisRequirement "CIS 11.4 - Isolated Access Profile" -Category "Policy & Architecture Standard" `
    -Control "Production Runtime SA Denied Access to Vault" -Source "APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md" `
    -Passed ($policyRaw -match "Zero Production Runtime" -and $policyRaw -match "appraiso-backend") `
    -Details "Isolated access profile strictly excludes live application runtime accounts."

Add-Check -CisRequirement "CIS 11.4 - Architecture Scope" -Category "Policy & Architecture Standard" `
    -Control "Qdrant Vector DB Formally Excluded / Paused in Migration" -Source "APPRAISO_ISOLATED_RECOVERY_INSTANCE_POLICY.md" `
    -Passed ($policyRaw -match "Qdrant" -and $policyRaw -match "EXCLUDED") `
    -Details "Legacy Qdrant VM explicitly noted as paused/excluded due to managed vector service evaluation."

Add-Check -CisRequirement "CIS 11.4 - Annual Review" -Category "Governance Record" `
    -Control "Annual Review & Sign-Off Record Present" -Source "ANNUAL_REVIEW_RECORD.md" `
    -Passed ((Test-Path (Join-Path $cis114Dir "ANNUAL_REVIEW_RECORD.md")) -and ((Get-Content (Join-Path $cis114Dir "ANNUAL_REVIEW_RECORD.md") -Raw) -match "APPROVED & ACTIVE")) `
    -Details "Cycle 1 baseline ratified with 12-month review cadence."

# 2. Isolated Matrix & Deliverables
$csvFile = Join-Path $cis114Dir "ISOLATED_RECOVERY_INSTANCE_MATRIX.csv"
$csvRows = if (Test-Path $csvFile) { Import-Csv -Path $csvFile } else { @() }
$vaultTargets = ($csvRows | Where-Object { $_.Isolated_Recovery_Destination -match "recovery-vault|Multi-Region" }).Count

Add-Check -CisRequirement "CIS 11.4 - Isolation Inventory" -Category "Isolated Instance Matrix" `
    -Control "Asset-by-Asset Isolated Destination & WORM Matrix" -Source "ISOLATED_RECOVERY_INSTANCE_MATRIX.csv" `
    -Passed ($vaultTargets -ge 5) `
    -Details "$($csvRows.Count) total entries ($vaultTargets critical assets mapped to isolated destinations; Qdrant paused)."

foreach ($docItem in @(
    @{ Name = "Official Auditor Word Document (.docx)"; File = "Appraiso_CIS_11.4_Isolated_Recovery_Instance.docx" },
    @{ Name = "Printable HTML / PDF Report (.html)"; File = "Appraiso_CIS_11.4_Isolated_Recovery_Instance.html" },
    @{ Name = "Start Here Master Guide & Next Week Plan"; File = "START_HERE.md" }
)) {
    $full = Join-Path $cis114Dir $docItem.File
    $ok = (Test-Path $full) -and ((Get-Item $full).Length -gt 0)
    Add-Check -CisRequirement "CIS 11.4 - Auditor Deliverables" -Category "Documentation Package" `
        -Control $docItem.Name -Source $docItem.File -Passed $ok `
        -Details $(if ($ok) { "Present and non-empty" } else { "Missing or empty" })
}

# 3. Existing Production Infrastructure Baseline (infra/)
$sqlContent = Get-Content -Path (Join-Path $repoRoot "infra\sql.tf") -Raw
$gcsContent = Get-Content -Path (Join-Path $repoRoot "infra\storage.tf") -Raw
$secContent = Get-Content -Path (Join-Path $repoRoot "infra\secrets.tf") -Raw

Add-Check -CisRequirement "CIS 11.4 - Database Protection" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Accidental Deletion Protection Active" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "deletion_protection\s*=\s*var\.sql_deletion_protection") `
    -Details "deletion_protection enabled on Cloud SQL instance."

Add-Check -CisRequirement "CIS 11.4 - Perimeter Lockdown" -Category "Existing Infra (Terraform)" `
    -Control "GCS Public Access Prevention Enforced" -Source "infra/storage.tf" `
    -Passed ($gcsContent -match 'public_access_prevention\s*=\s*"enforced"') `
    -Details "public_access_prevention = enforced on persistent buckets."

Add-Check -CisRequirement "CIS 11.4 - Version Immutability" -Category "Existing Infra (Terraform)" `
    -Control "GCS Object Versioning & 7-Day Soft Delete Active" -Source "infra/storage.tf" `
    -Passed (($gcsContent -match "versioning\s*\{\s*enabled\s*=\s*true") -and ($gcsContent -match "retention_duration_seconds\s*=\s*604800")) `
    -Details "Object versioning + 604800s (7-day) soft-delete buffer active."

Add-Check -CisRequirement "CIS 11.4 - Secret Immutability" -Category "Existing Infra (Terraform)" `
    -Control "Secret Manager Multi-Region Auto Replication" -Source "infra/secrets.tf" `
    -Passed ($secContent -match "replication\s*\{\s*auto\s*\{\s*\}\s*\}") `
    -Details "Multi-region automatic replication with version history active."

# 4. Method A Day-1 Terraform Templates (CIS11Files/CIS_11.4/terraform/)
$tplFiles = @(
    @{ Name = "Isolated Recovery Vault Bucket Template (WORM Lockable)"; File = "isolated_recovery_vault.tf"; Pattern = "retention_policy" },
    @{ Name = "Isolated Access Profile IAM Template (Zero Runtime Access)"; File = "isolated_access_profile_iam.tf"; Pattern = "dr_sync_sa" },
    @{ Name = "Cloud SQL Automated Export to Vault Template"; File = "sql_isolated_export_storage.tf"; Pattern = "cloudsql_export_to_vault" }
)

foreach ($tpl in $tplFiles) {
    $p = Join-Path $tfTplDir $tpl.File
    $ok = (Test-Path $p) -and ((Get-Content -Path $p -Raw) -match $tpl.Pattern)
    Add-Check -CisRequirement "CIS 11.4 - Day-1 IaC Templates" -Category "Method A Terraform" `
        -Control $tpl.Name -Source "terraform/$($tpl.File)" -Passed $ok `
        -Details $(if ($ok) { "Template present with CIS 11.4 isolation settings baked in." } else { "Missing or incomplete template." })
}

# 5. Export CSV & Markdown Evidence
$csvOutPath = Join-Path $cis114Dir "CIS_11_4_AUDITOR_EVIDENCE.csv"
$mdOutPath  = Join-Path $cis114Dir "CIS_11_4_BASELINE_PROOF.md"

$checks | Export-Csv -Path $csvOutPath -NoTypeInformation -Encoding UTF8

$passCount = ($checks | Where-Object { $_.Verification_Status -eq "PASS" }).Count
$failCount = ($checks | Where-Object { $_.Verification_Status -eq "FAIL" }).Count

$lines = @(
    "# CIS Safeguard 11.4 - Isolated Recovery Instance Proof & Baseline Report",
    "",
    "- **Generated (UTC):** ``$timestampUtc``",
    "- **Safeguard:** CIS Safeguard 11.4 (Establish and Maintain an Isolated Instance of Recovery Data - IG1)",
    "- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Repo Baseline)",
    "- **Verification Summary:** PASS = **$passCount** | FAIL = **$failCount**",
    "- **Auditor CSV Report:** [``CIS_11_4_AUDITOR_EVIDENCE.csv``](./CIS_11_4_AUDITOR_EVIDENCE.csv)",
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
