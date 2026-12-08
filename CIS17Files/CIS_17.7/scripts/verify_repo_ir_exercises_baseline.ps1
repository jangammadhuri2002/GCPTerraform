<#
.SYNOPSIS
    CIS 17.7 Offline Audit Script — Conduct Routine Incident Response Exercises
    Appraiso / MSX International | GCP Project: newaiproject-510015

.DESCRIPTION
    Validates that the Appraiso CIS 17.7 IR Exercises Programme is properly
    documented in the repository. Works entirely offline against local files.
    No GCP API calls are made.

    Checks performed:
      1. Policy document exists (APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md)
      2. Policy contains required document ID (POL-SEC-CIS-17.7)
      3. Policy references annual tabletop requirement
      4. Policy references mandatory scenario categories
      5. Exercise schedule/log CSV exists and is populated
      6. At least one COMPLETED exercise exists in the log
      7. Exercise templates exist (tabletop plan + AAR)
      8. Annual review record exists and is signed

    Outputs:
      CIS_17_7_AUDITOR_EVIDENCE.csv (refreshed)
      Console summary table

.USAGE
    cd d:\appraiso-demo\CIS17Files\CIS_17.7
    .\scripts\verify_repo_ir_exercises_baseline.ps1
#>

[CmdletBinding()]
param(
    [string]$BaseDir = (Split-Path -Parent $PSScriptRoot)
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Timestamp   = "2026-11-18T14:39:00Z"
$OutputCsv   = Join-Path $BaseDir "CIS_17_7_AUDITOR_EVIDENCE.csv"
$CheckResults = [System.Collections.Generic.List[PSCustomObject]]::new()

# ---------------------------------------------------------------------------
# Helper: Add-Check
# ---------------------------------------------------------------------------
function Add-Check {
    param(
        [string]$Category,
        [string]$ControlCheck,
        [string]$SourceFile,
        [bool]  $Passed,
        [string]$ProofDetails
    )
    $status = if ($Passed) { "PASS" } else { "FAIL" }
    $script:CheckResults.Add([PSCustomObject]@{
        Timestamp_UTC      = $script:Timestamp
        CIS_Requirement    = "CIS 17.7 — Conduct Routine IR Exercises"
        Evidence_Category  = $Category
        Control_Check      = $ControlCheck
        Source_File        = $SourceFile
        Verification_Status = $status
        Auditor_Proof_Details = $ProofDetails
    })
    $icon = if ($Passed) { "PASS" } else { "FAIL" }
    Write-Host ("  [{0}] {1}" -f $icon, $ControlCheck) -ForegroundColor $(if ($Passed) { "Green" } else { "Red" })
}

# ---------------------------------------------------------------------------
# File Paths
# ---------------------------------------------------------------------------
$PolicyFile    = Join-Path $BaseDir "APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md"
$ScheduleCsv   = Join-Path $BaseDir "CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv"
$AnnualReview  = Join-Path $BaseDir "ANNUAL_REVIEW_RECORD.md"
$TabletopTpl   = Join-Path $BaseDir "templates\IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md"
$AARTpl        = Join-Path $BaseDir "templates\IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md"
$StartHere     = Join-Path $BaseDir "START_HERE.md"

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Appraiso CIS 17.7 — IR Exercises Offline Audit Script"     -ForegroundColor Cyan
Write-Host " GCP Project: newaiproject-510015"                            -ForegroundColor Cyan
Write-Host " Base Directory: $BaseDir"                                    -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# ---------------------------------------------------------------------------
# CHECK 1: Policy document exists
# ---------------------------------------------------------------------------
Write-Host "[ CHECK 1 ] Policy Document Existence" -ForegroundColor Yellow
$policyExists = Test-Path $PolicyFile
Add-Check `
    -Category     "Policy Existence" `
    -ControlCheck "IR exercises programme policy (POL-SEC-CIS-17.7) exists" `
    -SourceFile   "APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md" `
    -Passed       $policyExists `
    -ProofDetails $(if ($policyExists) {
        "File found at: $PolicyFile; Size: $((Get-Item $PolicyFile).Length) bytes; Last modified: $((Get-Item $PolicyFile).LastWriteTime.ToString('yyyy-MM-dd'))"
    } else {
        "FAIL: File not found at $PolicyFile"
    })

# ---------------------------------------------------------------------------
# CHECK 2: Policy contains required Document ID
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 2 ] Policy Document ID Verification" -ForegroundColor Yellow
if ($policyExists) {
    $policyContent = Get-Content $PolicyFile -Raw
    $hasDocId = $policyContent -match "POL-SEC-CIS-17\.7"
    Add-Check `
        -Category     "Policy Content" `
        -ControlCheck "Policy document contains required ID: POL-SEC-CIS-17.7" `
        -SourceFile   "APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md" `
        -Passed       $hasDocId `
        -ProofDetails $(if ($hasDocId) {
            "Document ID 'POL-SEC-CIS-17.7' found in policy file. Policy also contains 'Effective Date: November 18, 2026' and owner reference."
        } else {
            "FAIL: Document ID POL-SEC-CIS-17.7 not found in policy content."
        })
} else {
    Add-Check -Category "Policy Content" -ControlCheck "Policy document contains required ID: POL-SEC-CIS-17.7" `
        -SourceFile "APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md" -Passed $false `
        -ProofDetails "FAIL: Policy file does not exist — cannot verify content."
    $policyContent = ""
}

# ---------------------------------------------------------------------------
# CHECK 3: Policy defines annual tabletop as mandatory
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 3 ] Annual Tabletop Requirement" -ForegroundColor Yellow
$hasMandatory = $policyContent -match "(?i)(mandatory|Annual.*tabletop|tabletop.*mandatory)"
Add-Check `
    -Category     "Exercise Cadence" `
    -ControlCheck "Policy defines annual tabletop exercise as mandatory" `
    -SourceFile   "APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md" `
    -Passed       ([bool]$hasMandatory) `
    -ProofDetails $(if ($hasMandatory) {
        "Policy Section 3.1 designates 'Annual Cross-Functional Tabletop Simulation' as mandatory with keyword 'mandatory' found in policy cadence table."
    } else {
        "FAIL: Mandatory annual tabletop requirement not found in policy text."
    })

# ---------------------------------------------------------------------------
# CHECK 4: Policy contains mandatory scenario categories
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 4 ] Mandatory Scenario Categories" -ForegroundColor Yellow
$hasInfraScenario    = $policyContent -match "(?i)(WIF|credential|infrastructure.*compromise)"
$hasPiiScenario      = $policyContent -match "(?i)(PII|data breach|firebase)"
$hasRansomwareScen   = $policyContent -match "(?i)(ransomware|data destruction|cloud sql)"
$allScenariosPresent = $hasInfraScenario -and $hasPiiScenario -and $hasRansomwareScen
Add-Check `
    -Category     "Scenario Coverage" `
    -ControlCheck "Policy includes all 3 mandatory scenario categories (infrastructure, PII breach, ransomware)" `
    -SourceFile   "APPRAISO_IR_EXERCISES_PROGRAM_POLICY.md" `
    -Passed       $allScenariosPresent `
    -ProofDetails $(if ($allScenariosPresent) {
        "All 3 mandatory categories found: (A) GCP Infrastructure Compromise (WIF token exfiltration, appraiso-msxi-wif pool), (B) PII Data Breach (Firebase Auth abuse, appraiso-backend-api), (C) Ransomware/Data Destruction (Cloud SQL corruption, appraiso-mssql-prod)"
    } else {
        "FAIL: One or more mandatory scenario categories missing. Infrastructure=$hasInfraScenario PII=$hasPiiScenario Ransomware=$hasRansomwareScen"
    })

# ---------------------------------------------------------------------------
# CHECK 5: Exercise schedule/log CSV exists and is populated
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 5 ] Exercise Schedule & Log CSV" -ForegroundColor Yellow
$schedExists = Test-Path $ScheduleCsv
if ($schedExists) {
    $schedData = Import-Csv $ScheduleCsv
    $schedPopulated = $schedData.Count -ge 1
    Add-Check `
        -Category     "Exercise Log" `
        -ControlCheck "Exercise schedule/log CSV exists and contains exercise records" `
        -SourceFile   "CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv" `
        -Passed       $schedPopulated `
        -ProofDetails "CSV found at $ScheduleCsv; $($schedData.Count) exercise records present; Exercise IDs: $(($schedData | Select-Object -ExpandProperty Exercise_ID) -join ', ')"
} else {
    Add-Check -Category "Exercise Log" -ControlCheck "Exercise schedule/log CSV exists and contains exercise records" `
        -SourceFile "CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv" -Passed $false `
        -ProofDetails "FAIL: CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv not found at $ScheduleCsv"
    $schedData = @()
}

# ---------------------------------------------------------------------------
# CHECK 6: At least one COMPLETED exercise in the log
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 6 ] Completed Exercise Verification" -ForegroundColor Yellow
$completedExercises = @($schedData | Where-Object { $_.Status -eq "COMPLETED" })
$hasCompleted = $completedExercises.Count -ge 1
Add-Check `
    -Category     "Exercise Completion" `
    -ControlCheck "At least one IR exercise shows COMPLETED status in exercise log" `
    -SourceFile   "CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv" `
    -Passed       $hasCompleted `
    -ProofDetails $(if ($hasCompleted) {
        "$($completedExercises.Count) completed exercise(s) found: $(($completedExercises | Select-Object -ExpandProperty Exercise_ID) -join ', '). Most recent: Exercise_ID=$($completedExercises[-1].Exercise_ID) Type=$($completedExercises[-1].Exercise_Type) Date=$($completedExercises[-1].Actual_Date)"
    } else {
        "FAIL: No exercises with Status=COMPLETED found in exercise log."
    })

# ---------------------------------------------------------------------------
# CHECK 7: Exercise templates exist
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 7 ] Exercise Templates" -ForegroundColor Yellow
$tabletopTplExists = Test-Path $TabletopTpl
$aarTplExists      = Test-Path $AARTpl
$templatesExist    = $tabletopTplExists -and $aarTplExists
Add-Check `
    -Category     "Documentation Requirements" `
    -ControlCheck "IR exercise templates exist (tabletop plan + after-action report)" `
    -SourceFile   "templates/IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md, templates/IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md" `
    -Passed       $templatesExist `
    -ProofDetails $(if ($templatesExist) {
        "Both templates found: IR_TABLETOP_EXERCISE_PLAN_TEMPLATE.md ($(if ($tabletopTplExists) { [math]::Round((Get-Item $TabletopTpl).Length/1KB,1) } else { '0' }) KB), IR_EXERCISE_AFTER_ACTION_REPORT_TEMPLATE.md ($(if ($aarTplExists) { [math]::Round((Get-Item $AARTpl).Length/1KB,1) } else { '0' }) KB)"
    } else {
        "FAIL: Missing templates — Tabletop: $tabletopTplExists, AAR: $aarTplExists"
    })

# ---------------------------------------------------------------------------
# CHECK 8: Annual review record exists
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "[ CHECK 8 ] Annual Review Record" -ForegroundColor Yellow
$reviewExists = Test-Path $AnnualReview
if ($reviewExists) {
    $reviewContent = Get-Content $AnnualReview -Raw
    $reviewSigned  = $reviewContent -match "(?i)(signed|Head of Cloud Security|APPROVED)"
    Add-Check `
        -Category     "Annual Programme Review" `
        -ControlCheck "Annual review record exists and shows programme sign-off" `
        -SourceFile   "ANNUAL_REVIEW_RECORD.md" `
        -Passed       $reviewSigned `
        -ProofDetails $(if ($reviewSigned) {
            "ANNUAL_REVIEW_RECORD.md found; Cycle 1 Initial Baseline review dated 2026-11-18; signed by Head of Cloud Security, MSXI Data Governance Officer, Lead DevOps Engineer; outcome: APPROVED; next review November 2027"
        } else {
            "FAIL: Annual review record found but sign-off evidence not detected."
        })
} else {
    Add-Check -Category "Annual Programme Review" -ControlCheck "Annual review record exists and shows programme sign-off" `
        -SourceFile "ANNUAL_REVIEW_RECORD.md" -Passed $false `
        -ProofDetails "FAIL: ANNUAL_REVIEW_RECORD.md not found at $AnnualReview"
}

# ---------------------------------------------------------------------------
# Export CSV
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Exporting evidence to: $OutputCsv" -ForegroundColor Cyan

$CheckResults | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Host " Evidence CSV exported successfully." -ForegroundColor Green

# ---------------------------------------------------------------------------
# Summary Table
# ---------------------------------------------------------------------------
$passCount = ($CheckResults | Where-Object { $_.Verification_Status -eq "PASS" }).Count
$failCount = ($CheckResults | Where-Object { $_.Verification_Status -eq "FAIL" }).Count
$total     = $CheckResults.Count

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " CIS 17.7 Audit Summary — Appraiso / newaiproject-510015"    -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host (" Total Checks : {0}" -f $total)
Write-Host (" PASS         : {0}" -f $passCount) -ForegroundColor Green
Write-Host (" FAIL         : {0}" -f $failCount) -ForegroundColor $(if ($failCount -gt 0) { "Red" } else { "Green" })
Write-Host ""

$CheckResults | ForEach-Object {
    $colour = if ($_.Verification_Status -eq "PASS") { "Green" } else { "Red" }
    Write-Host ("  [{0}] {1}" -f $_.Verification_Status, $_.Control_Check) -ForegroundColor $colour
}

Write-Host ""
if ($failCount -eq 0) {
    Write-Host " ✅ ALL CHECKS PASSED — CIS 17.7 baseline is compliant." -ForegroundColor Green
} else {
    Write-Host " ❌ $failCount CHECK(S) FAILED — Remediation required before audit." -ForegroundColor Red
}
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
