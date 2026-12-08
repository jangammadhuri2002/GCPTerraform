<#
.SYNOPSIS
    Appraiso CIS 17.1 --- Offline Baseline Audit Script
    verify_repo_ir_personnel_baseline.ps1

.DESCRIPTION
    Performs an offline (no GCP API calls) audit of the CIS_17.1 folder to verify that
    all required artifacts exist and contain the expected content, satisfying
    CIS Controls v8 Safeguard 17.1: Designate Personnel to Manage Incident Handling (IG1).

    Exports results to: CIS_17_1_AUDITOR_EVIDENCE.csv

.NOTES
    Run from inside the CIS_17.1\ folder:
        .\scripts\verify_repo_ir_personnel_baseline.ps1

    Author  : Appraiso Cloud Security Team
    Policy  : POL-SEC-CIS-17.1
    Version : 1.0
    Date    : 2026-11-18
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ------ Paths ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
$ScriptDir   = Split-Path -Parent $PSCommandPath
$RootDir     = Split-Path -Parent $ScriptDir          # CIS_17.1/
$OutputCSV   = Join-Path $RootDir "CIS_17_1_AUDITOR_EVIDENCE.csv"
$Timestamp   = "2026-11-18T14:39:00Z"
$GeneratedOn = (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ")

# ------ Evidence accumulator ------------------------------------------------------------------------------------------------------------------------------------------------------------------
$Evidence = [System.Collections.Generic.List[PSObject]]::new()
$PassCount = 0
$FailCount = 0

function Add-Check {
    param(
        [string]$Requirement,
        [string]$Category,
        [string]$CheckName,
        [string]$SourceFile,
        [bool]  $Passed,
        [string]$ProofDetails
    )
    $status = if ($Passed) { "PASS" } else { "FAIL" }
    if ($Passed) { $script:PassCount++ } else { $script:FailCount++ }

    $Evidence.Add([PSCustomObject]@{
        Timestamp_UTC       = $Timestamp
        CIS_Requirement     = $Requirement
        Evidence_Category   = $Category
        Control_Check       = $CheckName
        Source_File         = $SourceFile
        Verification_Status = $status
        Auditor_Proof_Details = $ProofDetails
    })

    $icon = if ($Passed) { "[PASS]" } else { "[FAIL]" }
    Write-Host "$icon $CheckName" -ForegroundColor $(if ($Passed) { "Green" } else { "Red" })
    if (-not $Passed) {
        Write-Host "       Details: $ProofDetails" -ForegroundColor Yellow
    }
}

$CIS = "CIS 17.1 - Designate Personnel to Manage Incident Handling"

Write-Host ""
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  Appraiso CIS 17.1 --- Offline Baseline Audit" -ForegroundColor Cyan
Write-Host "  Policy: POL-SEC-CIS-17.1 | GCP: newaiproject-510015" -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host ""

# ------ CHECK 1: Policy file exists ---------------------------------------------------------------------------------------------------------------------------------------------
Write-Host "------ Policy Document Checks ------------------------------------------------------------------------------------------------------------------------------" -ForegroundColor DarkCyan
$PolicyFile = Join-Path $RootDir "APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md"
$PolicyExists = Test-Path $PolicyFile

Add-Check -Requirement $CIS `
    -Category "Policy Documentation" `
    -CheckName "Policy file APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md exists" `
    -SourceFile "APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md" `
    -Passed $PolicyExists `
    -ProofDetails $(if ($PolicyExists) { "File found at $PolicyFile" } else { "FILE NOT FOUND: $PolicyFile" })

# ------ CHECK 2: Policy contains Document ID ---------------------------------------------------------------------------------------------------------------
if ($PolicyExists) {
    $PolicyContent = Get-Content $PolicyFile -Raw
    $HasPolicyID   = $PolicyContent -match "POL-SEC-CIS-17\.1"
    Add-Check -Requirement $CIS `
        -Category "Policy Documentation" `
        -CheckName "Policy contains Document ID 'POL-SEC-CIS-17.1'" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md" `
        -Passed $HasPolicyID `
        -ProofDetails $(if ($HasPolicyID) { "String 'POL-SEC-CIS-17.1' found in policy document" } else { "MISSING: 'POL-SEC-CIS-17.1' not found in policy" })

    $HasPrimaryIR  = $PolicyContent -match "Primary IR Lead"
    Add-Check -Requirement $CIS `
        -Category "Policy Documentation" `
        -CheckName "Policy designates 'Primary IR Lead'" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md" `
        -Passed $HasPrimaryIR `
        -ProofDetails $(if ($HasPrimaryIR) { "String 'Primary IR Lead' found in policy" } else { "MISSING: 'Primary IR Lead' not found in policy" })

    $HasBackupIR   = $PolicyContent -match "Backup IR Lead"
    Add-Check -Requirement $CIS `
        -Category "Policy Documentation" `
        -CheckName "Policy designates 'Backup IR Lead'" `
        -SourceFile "APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md" `
        -Passed $HasBackupIR `
        -ProofDetails $(if ($HasBackupIR) { "String 'Backup IR Lead' found in policy" } else { "MISSING: 'Backup IR Lead' not found in policy" })
} else {
    for ($i = 0; $i -lt 3; $i++) {
        Add-Check -Requirement $CIS -Category "Policy Documentation" `
            -CheckName "Policy content check (skipped --- file missing)" `
            -SourceFile "APPRAISO_INCIDENT_RESPONSE_PERSONNEL_POLICY.md" `
            -Passed $false -ProofDetails "Policy file not found; content checks skipped"
    }
}

# ------ CHECK 5: Annual review record ---------------------------------------------------------------------------------------------------------------------------------------
Write-Host ""
Write-Host "------ Governance Record Checks ------------------------------------------------------------------------------------------------------------------------" -ForegroundColor DarkCyan
$ReviewFile   = Join-Path $RootDir "ANNUAL_REVIEW_RECORD.md"
$ReviewExists = Test-Path $ReviewFile
if ($ReviewExists) {
    $ReviewContent  = Get-Content $ReviewFile -Raw
    $ReviewApproved = $ReviewContent -match "APPROVED & ACTIVE"
    Add-Check -Requirement $CIS `
        -Category "Governance" `
        -CheckName "Annual review record present and contains 'APPROVED & ACTIVE'" `
        -SourceFile "ANNUAL_REVIEW_RECORD.md" `
        -Passed $ReviewApproved `
        -ProofDetails $(if ($ReviewApproved) { "ANNUAL_REVIEW_RECORD.md contains 'APPROVED & ACTIVE'" } else { "MISSING: 'APPROVED & ACTIVE' not found in review record" })
} else {
    Add-Check -Requirement $CIS -Category "Governance" `
        -CheckName "Annual review record present and contains 'APPROVED & ACTIVE'" `
        -SourceFile "ANNUAL_REVIEW_RECORD.md" `
        -Passed $false -ProofDetails "FILE NOT FOUND: ANNUAL_REVIEW_RECORD.md"
}

# ------ CHECK 6: Personnel Register CSV ------------------------------------------------------------------------------------------------------------------------------
Write-Host ""
Write-Host "------ Personnel Register Checks ---------------------------------------------------------------------------------------------------------------------" -ForegroundColor DarkCyan
$RegisterFile   = Join-Path $RootDir "CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv"
$RegisterExists = Test-Path $RegisterFile
if ($RegisterExists) {
    $RegisterRows = Import-Csv $RegisterFile
    $RowCount     = ($RegisterRows | Measure-Object).Count
    $MinRows      = $RowCount -ge 5
    Add-Check -Requirement $CIS `
        -Category "Personnel Designation" `
        -CheckName "Personnel Register CSV contains at least 5 rows" `
        -SourceFile "CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv" `
        -Passed $MinRows `
        -ProofDetails "Row count: $RowCount (minimum required: 5)"

    $HasPrimary = $RegisterRows | Where-Object { $_."Primary_or_Backup" -eq "Primary" }
    Add-Check -Requirement $CIS `
        -Category "Personnel Designation" `
        -CheckName "Personnel Register contains a row with Primary_or_Backup = 'Primary'" `
        -SourceFile "CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv" `
        -Passed ($null -ne $HasPrimary) `
        -ProofDetails $(if ($null -ne $HasPrimary) { "Primary row found: $($HasPrimary.'Role_Title')" } else { "MISSING: No row with Primary_or_Backup='Primary'" })

    $HasBackup = $RegisterRows | Where-Object { $_."Primary_or_Backup" -eq "Backup" }
    Add-Check -Requirement $CIS `
        -Category "Personnel Designation" `
        -CheckName "Personnel Register contains a row with Primary_or_Backup = 'Backup'" `
        -SourceFile "CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv" `
        -Passed ($null -ne $HasBackup) `
        -ProofDetails $(if ($null -ne $HasBackup) { "Backup row found: $($HasBackup.'Role_Title')" } else { "MISSING: No row with Primary_or_Backup='Backup'" })
} else {
    for ($i = 0; $i -lt 3; $i++) {
        Add-Check -Requirement $CIS -Category "Personnel Designation" `
            -CheckName "Personnel Register check (skipped --- file missing)" `
            -SourceFile "CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv" `
            -Passed $false -ProofDetails "FILE NOT FOUND: CIS_17_1_INCIDENT_RESPONSE_PERSONNEL_REGISTER.csv"
    }
}

# ------ CHECK 7: START_HERE.md ------------------------------------------------------------------------------------------------------------------------------------------------------------
Write-Host ""
Write-Host "------ Deliverable Presence Checks ---------------------------------------------------------------------------------------------------------------" -ForegroundColor DarkCyan
$StartHere = Join-Path $RootDir "START_HERE.md"
Add-Check -Requirement $CIS -Category "Implementation Guide" `
    -CheckName "START_HERE.md implementation and auditor guide present" `
    -SourceFile "START_HERE.md" `
    -Passed (Test-Path $StartHere) `
    -ProofDetails $(if (Test-Path $StartHere) { "File found: START_HERE.md" } else { "FILE NOT FOUND: START_HERE.md" })

# ------ CHECK 8: Word document ------------------------------------------------------------------------------------------------------------------------------------------------------------
$DocxFile = Join-Path $RootDir "Appraiso_CIS_17.1_Incident_Response_Personnel.docx"
Add-Check -Requirement $CIS -Category "Deliverable" `
    -CheckName "Word compliance document exists (.docx)" `
    -SourceFile "Appraiso_CIS_17.1_Incident_Response_Personnel.docx" `
    -Passed (Test-Path $DocxFile) `
    -ProofDetails $(if (Test-Path $DocxFile) { "File found: Appraiso_CIS_17.1_Incident_Response_Personnel.docx" } else { "FILE NOT FOUND --- run: python generate_cis17_1_standalone_doc.py" })

# ------ CHECK 9: HTML report ------------------------------------------------------------------------------------------------------------------------------------------------------------------
$HtmlFile = Join-Path $RootDir "Appraiso_CIS_17.1_Incident_Response_Personnel.html"
Add-Check -Requirement $CIS -Category "Deliverable" `
    -CheckName "HTML compliance report exists (.html)" `
    -SourceFile "Appraiso_CIS_17.1_Incident_Response_Personnel.html" `
    -Passed (Test-Path $HtmlFile) `
    -ProofDetails $(if (Test-Path $HtmlFile) { "File found: Appraiso_CIS_17.1_Incident_Response_Personnel.html" } else { "FILE NOT FOUND --- run: python generate_cis17_1_standalone_doc.py" })

# ------ Export CSV ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Write-Host ""
Write-Host "------ Exporting Evidence CSV ------------------------------------------------------------------------------------------------------------------------------" -ForegroundColor DarkCyan
$Evidence | Export-Csv -Path $OutputCSV -NoTypeInformation -Encoding UTF8
Write-Host "[OK] Evidence exported to: $OutputCSV" -ForegroundColor Green

# ------ Summary ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
$Total = $PassCount + $FailCount
Write-Host ""
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  AUDIT SUMMARY --- CIS 17.1 (POL-SEC-CIS-17.1)" -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  Total Checks : $Total"
Write-Host "  Passed       : $PassCount" -ForegroundColor Green
Write-Host "  Failed       : $FailCount" -ForegroundColor $(if ($FailCount -eq 0) { "Green" } else { "Red" })
Write-Host "  Evidence CSV : $OutputCSV"
Write-Host "====================================================================" -ForegroundColor Cyan

if ($FailCount -eq 0) {
    Write-Host "  --- ALL CHECKS PASSED --- CIS 17.1 baseline verified" -ForegroundColor Green
} else {
    Write-Host "  --- REMEDIATION REQUIRED --- $FailCount check(s) failed" -ForegroundColor Red
    Write-Host "     Review the evidence CSV for details and remediate before audit." -ForegroundColor Yellow
}
Write-Host ""

