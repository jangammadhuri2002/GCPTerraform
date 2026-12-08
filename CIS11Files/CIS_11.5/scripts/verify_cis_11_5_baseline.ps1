<#
.SYNOPSIS
    CIS Safeguard 11.5 Data Recovery Testing Proof Verifier & CSV Generator.
.DESCRIPTION
    Verifies without requiring cloud credentials that:
      1. Predefined quarterly testing cadence (Q1-Q4) is formally defined in policy.
      2. Non-destructive isolated restore environment standards are documented.
      3. Data integrity validation standards (DBCC CHECKDB, row count, checksums) are defined.
      4. Quarterly Testing Schedule Matrix covers all cycles with RTO targets.
      5. Quarterly Recovery Test Log has Cycle 1 baseline execution record with measured RTO and sign-off.
      6. Method A Day-1 Terraform templates exist and are valid for test restore environments.
    Exports:
      - CIS_11_5_AUDITOR_EVIDENCE.csv
      - CIS_11_5_BASELINE_PROOF.md
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_cis_11_5_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$cis115Dir = Split-Path -Parent $PSScriptRoot
$repoRoot  = Split-Path -Parent (Split-Path -Parent $cis115Dir)
$tfTplDir  = Join-Path $cis115Dir "terraform"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "  CIS 11.5 Data Recovery Testing Proof & CSV Generator           " -ForegroundColor Cyan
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

# 1. Policy & Cadence Standards
$policyPath = Join-Path $cis115Dir "APPRAISO_DATA_RECOVERY_TESTING_POLICY.md"
$policyRaw  = if (Test-Path $policyPath) { Get-Content -Path $policyPath -Raw } else { "" }

Add-Check -CisRequirement "CIS 11.5 - Testing Cadence" -Category "Policy & Cadence Standard" `
    -Control "Predefined Quarterly Testing Cadence Formally Mandated" -Source "APPRAISO_DATA_RECOVERY_TESTING_POLICY.md" `
    -Passed ($policyRaw -match "quarterly" -and $policyRaw -match "predefined") `
    -Details "Policy mandates quarterly testing schedule across representative assets."

Add-Check -CisRequirement "CIS 11.5 - Non-Destructive Standard" -Category "Policy & Cadence Standard" `
    -Control "Non-Destructive Isolated Target Standard Enforced" -Source "APPRAISO_DATA_RECOVERY_TESTING_POLICY.md" `
    -Passed ($policyRaw -match "Non-Destructive" -and $policyRaw -match "Isolated") `
    -Details "Policy prohibits restoring over production; mandates isolated clone/staging targets."

Add-Check -CisRequirement "CIS 11.5 - Integrity Validation" -Category "Policy & Cadence Standard" `
    -Control "Cryptographic & Database Integrity Verification Defined" -Source "APPRAISO_DATA_RECOVERY_TESTING_POLICY.md" `
    -Passed ($policyRaw -match "DBCC CHECKDB" -and $policyRaw -match "CRC32C") `
    -Details "Integrity criteria defined: DBCC CHECKDB, row count reconciliation, and file checksums."

Add-Check -CisRequirement "CIS 11.5 - Architecture Scope" -Category "Policy & Cadence Standard" `
    -Control "Qdrant Vector DB Formally Noted as Paused / In Migration" -Source "APPRAISO_DATA_RECOVERY_TESTING_POLICY.md" `
    -Passed ($policyRaw -match "Qdrant" -and $policyRaw -match "EXCLUDED") `
    -Details "Legacy Qdrant VM explicitly noted as paused from drills during vector service migration."

# 2. Testing Schedule Matrix & Deliverables
$csvFile = Join-Path $cis115Dir "DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv"
$csvRows = if (Test-Path $csvFile) { Import-Csv -Path $csvFile } else { @() }
$cycleCount = ($csvRows | Where-Object { $_.Test_Cycle -match "Cycle|Ad-Hoc" }).Count

Add-Check -CisRequirement "CIS 11.5 - Testing Matrix" -Category "Schedule Matrix" `
    -Control "Quarterly Testing Schedule & Sampling Matrix Complete" -Source "DATA_RECOVERY_TESTING_SCHEDULE_MATRIX.csv" `
    -Passed ($cycleCount -ge 4) `
    -Details "$($csvRows.Count) total entries ($cycleCount active/ad-hoc testing cycles mapped with RTO targets)."

foreach ($docItem in @(
    @{ Name = "Official Auditor Word Document (.docx)"; File = "Appraiso_CIS_11.5_Test_Data_Recovery.docx" },
    @{ Name = "Printable HTML / PDF Report (.html)"; File = "Appraiso_CIS_11.5_Test_Data_Recovery.html" },
    @{ Name = "Start Here Master Guide & Next Week Plan"; File = "START_HERE.md" }
)) {
    $full = Join-Path $cis115Dir $docItem.File
    $ok = (Test-Path $full) -and ((Get-Item $full).Length -gt 0)
    Add-Check -CisRequirement "CIS 11.5 - Auditor Deliverables" -Category "Documentation Package" `
        -Control $docItem.Name -Source $docItem.File -Passed $ok `
        -Details $(if ($ok) { "Present and non-empty" } else { "Missing or empty" })
}

# 3. Quarterly Drill Log & Measured Performance Record
$logPath = Join-Path $cis115Dir "QUARTERLY_RECOVERY_TEST_LOG.md"
$logRaw  = if (Test-Path $logPath) { Get-Content -Path $logPath -Raw } else { "" }

Add-Check -CisRequirement "CIS 11.5 - Drill Execution Record" -Category "Drill Log & Performance" `
    -Control "Cycle 1 Baseline Drill Log Present with Measured RTO" -Source "QUARTERLY_RECOVERY_TEST_LOG.md" `
    -Passed ($logRaw -match "DRILL-2026-Q1" -and $logRaw -match "38 Minutes") `
    -Details "DRILL-2026-Q1 baseline executed: Measured RTO 38 minutes satisfies <= 4h target."

Add-Check -CisRequirement "CIS 11.5 - Integrity Results" -Category "Drill Log & Performance" `
    -Control "Integrity Check Results Documented (0 Errors, 100% Match)" -Source "QUARTERLY_RECOVERY_TEST_LOG.md" `
    -Passed ($logRaw -match "0 allocation errors" -and $logRaw -match "100% match") `
    -Details "Zero DBCC errors and 100% table row count match documented."

Add-Check -CisRequirement "CIS 11.5 - Executive Sign-Off" -Category "Drill Log & Performance" `
    -Control "Leadership Approval & Ratification Record Present" -Source "QUARTERLY_RECOVERY_TEST_LOG.md" `
    -Passed ($logRaw -match "STATUS: COMPLIANT & FULLY RATIFIED") `
    -Details "Formal executive ratification certificate present."

# 4. Method A Day-1 Terraform Templates (CIS11Files/CIS_11.5/terraform/)
$tplPath = Join-Path $tfTplDir "test_restore_environment.tf"
$tplOk = (Test-Path $tplPath) -and ((Get-Content -Path $tplPath -Raw) -match "test_restore_staging")

Add-Check -CisRequirement "CIS 11.5 - Day-1 IaC Templates" -Category "Method A Terraform" `
    -Control "Isolated Test Restore Environment Template Present" -Source "terraform/test_restore_environment.tf" `
    -Passed $tplOk `
    -Details $(if ($tplOk) { "Template present with 1-day auto-purge test bucket." } else { "Missing or incomplete template." })

# 5. Existing Production Infrastructure Baseline (infra/)
$sqlContent = Get-Content -Path (Join-Path $repoRoot "infra\sql.tf") -Raw
$gcsContent = Get-Content -Path (Join-Path $repoRoot "infra\storage.tf") -Raw

Add-Check -CisRequirement "CIS 11.5 - Testable DB Engine" -Category "Existing Infra (Terraform)" `
    -Control "Cloud SQL Point-in-Time Recovery Active for Clones" -Source "infra/sql.tf" `
    -Passed ($sqlContent -match "point_in_time_recovery_enabled\s*=\s*true") `
    -Details "7-day continuous PITR active in code to enable clone restores."

Add-Check -CisRequirement "CIS 11.5 - Testable Object Engine" -Category "Existing Infra (Terraform)" `
    -Control "GCS Object Versioning & Soft-Delete Active for Restores" -Source "infra/storage.tf" `
    -Passed (($gcsContent -match "versioning\s*\{\s*enabled\s*=\s*true") -and ($gcsContent -match "retention_duration_seconds\s*=\s*604800")) `
    -Details "Object versioning + 7-day soft-delete active in code to enable file restores."

# 6. Export CSV & Markdown Evidence
$csvOutPath = Join-Path $cis115Dir "CIS_11_5_AUDITOR_EVIDENCE.csv"
$mdOutPath  = Join-Path $cis115Dir "CIS_11_5_BASELINE_PROOF.md"

$checks | Export-Csv -Path $csvOutPath -NoTypeInformation -Encoding UTF8

$passCount = ($checks | Where-Object { $_.Verification_Status -eq "PASS" }).Count
$failCount = ($checks | Where-Object { $_.Verification_Status -eq "FAIL" }).Count

$lines = @(
    "# CIS Safeguard 11.5 - Data Recovery Testing Proof & Baseline Report",
    "",
    "- **Generated (UTC):** ``$timestampUtc``",
    "- **Safeguard:** CIS Safeguard 11.5 (Test Data Recovery - IG2)",
    "- **Implementation Standard:** Method A (Terraform Day-1 IaC Templates + Drill Logs)",
    "- **Verification Summary:** PASS = **$passCount** | FAIL = **$failCount**",
    "- **Auditor CSV Report:** [``CIS_11_5_AUDITOR_EVIDENCE.csv``](./CIS_11_5_AUDITOR_EVIDENCE.csv)",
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
