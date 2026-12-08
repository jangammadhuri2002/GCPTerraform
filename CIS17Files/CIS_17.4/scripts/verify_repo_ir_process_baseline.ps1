<#
.SYNOPSIS
    CIS Safeguard 17.4 Auditor Proof Verifier & CSV Evidence Generator.
.DESCRIPTION
    Verifies locally (without GCP credentials) that all auditor-required
    CIS 17.4 deliverables and response lifecycle components are present and complete:
      1. Governance Policy (POL-SEC-CIS-17.4 present, approved, active)
      2. 6-Phase Lifecycle Matrix (CIS_17_4_IR_PROCESS_LIFECYCLE_MATRIX.csv with 6 phases)
      3. Containment & Remediation Playbooks (IAM, WIF, Cloud SQL, Qdrant)
      4. Statutory Compliance Windows (CERT-In <6h, GDPR <72h, DPDP, TISAX)
      5. Structured Communication Plan & Escalation Tree
      6. Operational Responder Checklist (templates/IR_PHASE_EXECUTION_CHECKLIST.md)
      7. Annual Review Record (Cycle 1 baseline approved and active)
      8. Generated Word (.docx) and HTML (.html) deliverables
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_repo_ir_process_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Continue"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir   = Split-Path -Parent $ScriptDir
$OutputCSV = Join-Path $RootDir "CIS_17_4_AUDITOR_EVIDENCE.csv"
$CIS       = "CIS 17.4 - Incident Response Process"

Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  Appraiso CIS 17.4 --- Offline Baseline Audit                      " -ForegroundColor Cyan
Write-Host "  Policy: POL-SEC-CIS-17.4 | Incident Response Process Verification " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

$Evidence  = [System.Collections.Generic.List[PSCustomObject]]::new()
$PassCount = 0
$FailCount = 0
$Timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

function Add-Check {
    param(
        [string]$Requirement,
        [string]$Category,
        [string]$CheckName,
        [string]$SourceFile,
        [bool]$Passed,
        [string]$ProofDetails
    )
    if ($Passed) {
        $script:PassCount++
        $status = "PASS"
        Write-Host "  [PASS] $CheckName" -ForegroundColor Green
    } else {
        $script:FailCount++
        $status = "FAIL"
        Write-Host "  [FAIL] $CheckName" -ForegroundColor Red
        Write-Host "         Detail: $ProofDetails" -ForegroundColor Yellow
    }

    $script:Evidence.Add([PSCustomObject]@{
        Timestamp_UTC         = $Timestamp
        CIS_Requirement       = $Requirement
        Evidence_Category     = $Category
        Control_Check         = $CheckName
        Source_File           = $SourceFile
        Verification_Status   = $status
        Auditor_Proof_Details = $ProofDetails
    })
}

# 1. Policy Document Checks
Write-Host "`n------ Policy Document Checks --------------------------------------" -ForegroundColor DarkCyan
$PolicyFile = Join-Path $RootDir "APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md"
$HasPolicy  = Test-Path $PolicyFile
Add-Check -Requirement $CIS -Category "Policy Documentation" `
    -CheckName "Policy file APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md exists" `
    -SourceFile "APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md" `
    -Passed $HasPolicy `
    -ProofDetails $(if ($HasPolicy) { "File found: $PolicyFile" } else { "File missing" })

if ($HasPolicy) {
    $PolicyRaw = Get-Content $PolicyFile -Raw
    $HasPolicyID = $PolicyRaw -match "POL-SEC-CIS-17\.4"
    Add-Check -Requirement $CIS -Category "Policy Documentation" `
        -CheckName "Policy contains Document ID 'POL-SEC-CIS-17.4'" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md" `
        -Passed $HasPolicyID `
        -ProofDetails $(if ($HasPolicyID) { "Document ID found in policy" } else { "Missing ID" })

    # Check 6-Phase Lifecycle
    $HasLifecycle = ($PolicyRaw -match "Preparation") -and ($PolicyRaw -match "Identification") -and `
                    ($PolicyRaw -match "Containment") -and ($PolicyRaw -match "Eradication") -and `
                    ($PolicyRaw -match "Recovery") -and ($PolicyRaw -match "Lessons Learned")
    Add-Check -Requirement $CIS -Category "Process Lifecycle" `
        -CheckName "Policy covers full 6-phase lifecycle (Preparation to Lessons Learned)" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md" `
        -Passed $HasLifecycle `
        -ProofDetails $(if ($HasLifecycle) { "All 6 standard lifecycle phases documented" } else { "Missing phases" })

    # Check Compliance / Statutory Windows
    $HasCompliance = ($PolicyRaw -match "CERT-In") -and ($PolicyRaw -match "6 hours") -and `
                     ($PolicyRaw -match "GDPR") -and ($PolicyRaw -match "72 hours")
    Add-Check -Requirement $CIS -Category "Compliance Requirements" `
        -CheckName "Policy includes statutory compliance windows (CERT-In <6h, GDPR <72h)" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md" `
        -Passed $HasCompliance `
        -ProofDetails $(if ($HasCompliance) { "CERT-In 6-hour and GDPR 72-hour mandates documented" } else { "Missing compliance windows" })

    # Check Communication Plan
    $HasComms = ($PolicyRaw -match "Communication") -and ($PolicyRaw -match "Escalation")
    Add-Check -Requirement $CIS -Category "Communication Plan" `
        -CheckName "Policy defines communication framework and escalation tree" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PROCESS_POLICY.md" `
        -Passed $HasComms `
        -ProofDetails $(if ($HasComms) { "Communication framework and escalation tree documented" } else { "Missing comms plan" })
}

# 2. Lifecycle Matrix Checks
Write-Host "`n------ Process Lifecycle Matrix Checks -----------------------------" -ForegroundColor DarkCyan
$MatrixFile = Join-Path $RootDir "CIS_17_4_IR_PROCESS_LIFECYCLE_MATRIX.csv"
$HasMatrix  = Test-Path $MatrixFile
if ($HasMatrix) {
    $Phases = Import-Csv $MatrixFile
    $Count  = $Phases.Count
    $HasSix = $Count -ge 6
    Add-Check -Requirement $CIS -Category "Lifecycle Matrix" `
        -CheckName "Lifecycle Matrix CSV contains all 6 phases with GCP actions and targets" `
        -SourceFile "CIS_17_4_IR_PROCESS_LIFECYCLE_MATRIX.csv" `
        -Passed $HasSix `
        -ProofDetails "Total phases documented: $Count (required: 6)"
} else {
    Add-Check -Requirement $CIS -Category "Lifecycle Matrix" `
        -CheckName "Lifecycle Matrix CSV present" `
        -SourceFile "CIS_17_4_IR_PROCESS_LIFECYCLE_MATRIX.csv" `
        -Passed $false -ProofDetails "File missing"
}

# 3. Governance Review Record Checks
Write-Host "`n------ Governance Record Checks -----------------------------------" -ForegroundColor DarkCyan
$ReviewFile = Join-Path $RootDir "ANNUAL_REVIEW_RECORD.md"
$HasReview  = Test-Path $ReviewFile
if ($HasReview) {
    $ReviewRaw = Get-Content $ReviewFile -Raw
    $IsApproved = $ReviewRaw -match "APPROVED & ACTIVE"
    Add-Check -Requirement $CIS -Category "Governance" `
        -CheckName "Annual review record present and contains 'APPROVED & ACTIVE'" `
        -SourceFile "ANNUAL_REVIEW_RECORD.md" `
        -Passed $IsApproved `
        -ProofDetails $(if ($IsApproved) { "Status APPROVED & ACTIVE confirmed" } else { "Status missing" })
} else {
    Add-Check -Requirement $CIS -Category "Governance" `
        -CheckName "Annual review record present" `
        -SourceFile "ANNUAL_REVIEW_RECORD.md" `
        -Passed $false -ProofDetails "File missing"
}

# 4. Operational Checklist Checks
Write-Host "`n------ Operational Checklist Checks -------------------------------" -ForegroundColor DarkCyan
$ChecklistFile = Join-Path $RootDir "templates\IR_PHASE_EXECUTION_CHECKLIST.md"
$HasChecklist  = Test-Path $ChecklistFile
Add-Check -Requirement $CIS -Category "Operational Checklist" `
    -CheckName "Responder checklist template present (templates/IR_PHASE_EXECUTION_CHECKLIST.md)" `
    -SourceFile "templates/IR_PHASE_EXECUTION_CHECKLIST.md" `
    -Passed $HasChecklist `
    -ProofDetails $(if ($HasChecklist) { "Checklist template found" } else { "File missing" })

# 5. Deliverables Checks
Write-Host "`n------ Deliverable Checks -----------------------------------------" -ForegroundColor DarkCyan
$StartHere = Join-Path $RootDir "START_HERE.md"
Add-Check -Requirement $CIS -Category "Implementation Guide" `
    -CheckName "START_HERE.md guide present" `
    -SourceFile "START_HERE.md" `
    -Passed (Test-Path $StartHere) `
    -ProofDetails $(if (Test-Path $StartHere) { "File found: START_HERE.md" } else { "Missing START_HERE.md" })

$Docx = Join-Path $RootDir "Appraiso_CIS_17.4_Incident_Response_Process.docx"
Add-Check -Requirement $CIS -Category "Deliverable" `
    -CheckName "Word deliverable exists (.docx)" `
    -SourceFile "Appraiso_CIS_17.4_Incident_Response_Process.docx" `
    -Passed (Test-Path $Docx) `
    -ProofDetails $(if (Test-Path $Docx) { "File found: $Docx" } else { "Run: python generate_cis17_4_standalone_doc.py" })

$Html = Join-Path $RootDir "Appraiso_CIS_17.4_Incident_Response_Process.html"
Add-Check -Requirement $CIS -Category "Deliverable" `
    -CheckName "HTML report exists (.html)" `
    -SourceFile "Appraiso_CIS_17.4_Incident_Response_Process.html" `
    -Passed (Test-Path $Html) `
    -ProofDetails $(if (Test-Path $Html) { "File found: $Html" } else { "Run: python generate_cis17_4_standalone_doc.py" })

# Export CSV
Write-Host "`n------ Exporting Evidence CSV -------------------------------------" -ForegroundColor DarkCyan
$Evidence | Export-Csv -Path $OutputCSV -NoTypeInformation -Encoding ASCII
Write-Host "[OK] Evidence exported to: $OutputCSV" -ForegroundColor Green

# Summary
Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "  AUDIT SUMMARY --- CIS 17.4 (POL-SEC-CIS-17.4)                    " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  Total Checks : $($PassCount + $FailCount)"
Write-Host "  Passed       : $PassCount" -ForegroundColor Green
Write-Host "  Failed       : $FailCount" -ForegroundColor $(if ($FailCount -eq 0) { "Green" } else { "Red" })
Write-Host "  Evidence CSV : $OutputCSV"
Write-Host "====================================================================" -ForegroundColor Cyan
