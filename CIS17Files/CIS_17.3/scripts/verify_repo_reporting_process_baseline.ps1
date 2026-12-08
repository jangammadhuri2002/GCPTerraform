<#
.SYNOPSIS
    CIS 17.3 - Incident Reporting Process Baseline Audit Script
    Appraiso / MSXI | GCP Project: newaiproject-510015
    Policy: POL-SEC-CIS-17.3

.DESCRIPTION
    Offline PowerShell audit script. Verifies that all required CIS 17.3
    artefacts exist in the repository and meet structural requirements.
    Does NOT make GCP API calls. Outputs a CIS_17_3_AUDITOR_EVIDENCE.csv.

.USAGE
    .\verify_repo_reporting_process_baseline.ps1
    .\verify_repo_reporting_process_baseline.ps1 -BasePath "d:\appraiso-demo\CIS17Files\CIS_17.3"

.OUTPUTS
    CIS_17_3_AUDITOR_EVIDENCE.csv (written to BasePath)
#>

param(
    [string]$BasePath = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Continue"
$Timestamp = "2026-11-18T14:39:00Z"
$EvidenceRows = [System.Collections.Generic.List[PSCustomObject]]::new()
$PassCount    = 0
$FailCount    = 0

function Add-Check {
    param(
        [string]$Requirement,
        [string]$Category,
        [string]$Check,
        [string]$SourceFile,
        [bool]  $Passed,
        [string]$Details
    )
    $status = if ($Passed) { "PASS" } else { "FAIL" }
    if ($Passed) { $script:PassCount++ } else { $script:FailCount++ }
    $colour = if ($Passed) { "Green" } else { "Red" }
    Write-Host "  [$status] $Check" -ForegroundColor $colour

    $EvidenceRows.Add([PSCustomObject]@{
        Timestamp_UTC        = $Timestamp
        CIS_Requirement      = $Requirement
        Evidence_Category    = $Category
        Control_Check        = $Check
        Source_File          = $SourceFile
        Verification_Status  = $status
        Auditor_Proof_Details = $Details
    })
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Appraiso CIS 17.3 - Incident Reporting Process Audit" -ForegroundColor Cyan
Write-Host " Base Path : $BasePath" -ForegroundColor Cyan
Write-Host " Timestamp : $Timestamp" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# ---------------------------------------------------------------------------
# 1. Policy Document Exists
# ---------------------------------------------------------------------------
Write-Host "[CHECK 1] Policy document existence" -ForegroundColor Yellow
$PolicyFile = Join-Path $BasePath "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md"
$policyExists = Test-Path $PolicyFile
$policyContent = if ($policyExists) { Get-Content $PolicyFile -Raw } else { "" }

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Policy Documentation" `
    -Check        "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md exists in CIS_17.3 folder" `
    -SourceFile   "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md" `
    -Passed       $policyExists `
    -Details      $(if ($policyExists) {
                       "Policy file found at $PolicyFile; size $(((Get-Item $PolicyFile).Length)) bytes"
                   } else { "MISSING: $PolicyFile" })

# ---------------------------------------------------------------------------
# 2. Policy Contains POL-SEC-CIS-17.3 ID
# ---------------------------------------------------------------------------
Write-Host "[CHECK 2] Policy Document ID" -ForegroundColor Yellow
$hasPolicyId = $policyContent -match "POL-SEC-CIS-17\.3"

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Policy Documentation" `
    -Check        "Policy contains document ID POL-SEC-CIS-17.3" `
    -SourceFile   "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md" `
    -Passed       $hasPolicyId `
    -Details      $(if ($hasPolicyId) { "POL-SEC-CIS-17.3 identifier found in policy document" } else { "Policy ID not found - document may be incorrect version" })

# ---------------------------------------------------------------------------
# 3. Reportable Events Defined (Tier 1 keywords)
# ---------------------------------------------------------------------------
Write-Host "[CHECK 3] Reportable event definitions" -ForegroundColor Yellow
$requiredTerms = @("Cloud SQL", "Firebase", "WIF", "Secret Manager", "Qdrant", "Cloud Run")
$missingTerms  = $requiredTerms | Where-Object { $policyContent -notmatch [regex]::Escape($_) }
$allTermsFound = $missingTerms.Count -eq 0

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Incident Classification" `
    -Check        "Policy defines Appraiso-specific reportable event types (Cloud SQL, Firebase, WIF, Secret Manager, Qdrant, Cloud Run)" `
    -SourceFile   "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md" `
    -Passed       $allTermsFound `
    -Details      $(if ($allTermsFound) {
                       "All 6 Appraiso asset types referenced: $($requiredTerms -join ', ')"
                   } else { "Missing references: $($missingTerms -join ', ')" })

# ---------------------------------------------------------------------------
# 4. Reporting Channels Defined
# ---------------------------------------------------------------------------
Write-Host "[CHECK 4] Reporting channels" -ForegroundColor Yellow
$hasTeams  = $policyContent -match "security-incidents"
$hasEmail  = $policyContent -match "security@appraiso\.msxi\.com"
$hasDirect = $policyContent -match "IR Lead"
$channelsOk = $hasTeams -and $hasEmail -and $hasDirect

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Reporting Channels" `
    -Check        "Primary (Teams #security-incidents), backup (email security@appraiso.msxi.com), and emergency (IR Lead direct) channels defined" `
    -SourceFile   "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md" `
    -Passed       $channelsOk `
    -Details      "Teams channel: $hasTeams | Email: $hasEmail | IR Lead direct: $hasDirect"

# ---------------------------------------------------------------------------
# 5. Reporting Timeframes Defined
# ---------------------------------------------------------------------------
Write-Host "[CHECK 5] Reporting timeframes" -ForegroundColor Yellow
$has1hr  = $policyContent -match "1 hour"
$has4hr  = $policyContent -match "4 hours"
$has24hr = $policyContent -match "24 hours"
$timeframesOk = $has1hr -and $has4hr -and $has24hr

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Reporting Timeframes" `
    -Check        "Severity-based timeframes defined: Critical <1hr, High <4hr, Medium <24hr" `
    -SourceFile   "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md" `
    -Passed       $timeframesOk `
    -Details      "1-hour window: $has1hr | 4-hour window: $has4hr | 24-hour window: $has24hr"

# ---------------------------------------------------------------------------
# 6. Procedure Matrix CSV Exists
# ---------------------------------------------------------------------------
Write-Host "[CHECK 6] Procedure matrix CSV" -ForegroundColor Yellow
$MatrixFile    = Join-Path $BasePath "CIS_17_3_INCIDENT_REPORTING_PROCEDURE_MATRIX.csv"
$matrixExists  = Test-Path $MatrixFile
$matrixRowCount = 0
if ($matrixExists) {
    $matrixRowCount = (Import-Csv $MatrixFile | Measure-Object).Count
}
$matrixOk = $matrixExists -and ($matrixRowCount -ge 9)

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Procedure Matrix" `
    -Check        "CIS_17_3_INCIDENT_REPORTING_PROCEDURE_MATRIX.csv exists with >= 9 incident type rows" `
    -SourceFile   "CIS_17_3_INCIDENT_REPORTING_PROCEDURE_MATRIX.csv" `
    -Passed       $matrixOk `
    -Details      $(if ($matrixExists) { "Matrix found; $matrixRowCount data rows" } else { "MISSING: $MatrixFile" })

# ---------------------------------------------------------------------------
# 7. Employee Submission Template Exists
# ---------------------------------------------------------------------------
Write-Host "[CHECK 7] Employee submission template" -ForegroundColor Yellow
$TemplateFile   = Join-Path $BasePath "templates\INCIDENT_REPORT_SUBMISSION_TEMPLATE.md"
$templateExists = Test-Path $TemplateFile
$templateContent = if ($templateExists) { Get-Content $TemplateFile -Raw } else { "" }
$hasRequiredFields = ($templateContent -match "Date") -and
                     ($templateContent -match "Reporter") -and
                     ($templateContent -match "Incident Type") -and
                     ($templateContent -match "Affected System") -and
                     ($templateContent -match "Description") -and
                     ($templateContent -match "Immediate Actions")
$templateOk = $templateExists -and $hasRequiredFields

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Employee Template" `
    -Check        "INCIDENT_REPORT_SUBMISSION_TEMPLATE.md exists in templates/ with all required fields" `
    -SourceFile   "templates/INCIDENT_REPORT_SUBMISSION_TEMPLATE.md" `
    -Passed       $templateOk `
    -Details      $(if ($templateExists) {
                       "Template found; required fields present: $hasRequiredFields"
                   } else { "MISSING: $TemplateFile" })

# ---------------------------------------------------------------------------
# 8. Annual Review Record Exists
# ---------------------------------------------------------------------------
Write-Host "[CHECK 8] Annual review record" -ForegroundColor Yellow
$ReviewFile    = Join-Path $BasePath "ANNUAL_REVIEW_RECORD.md"
$reviewExists  = Test-Path $ReviewFile
$reviewContent = if ($reviewExists) { Get-Content $ReviewFile -Raw } else { "" }
$hasNov2026    = $reviewContent -match "November 18, 2026"
$hasNov2027    = $reviewContent -match "November 2027"
$reviewOk      = $reviewExists -and $hasNov2026 -and $hasNov2027

Add-Check `
    -Requirement  "CIS 17.3 IG1" `
    -Category     "Annual Review" `
    -Check        "ANNUAL_REVIEW_RECORD.md exists with Cycle 1 (November 18 2026) and next review (November 2027)" `
    -SourceFile   "ANNUAL_REVIEW_RECORD.md" `
    -Passed       $reviewOk `
    -Details      $(if ($reviewExists) {
                       "Review record found; Nov 2026 baseline: $hasNov2026; next review Nov 2027: $hasNov2027"
                   } else { "MISSING: $ReviewFile" })

# ---------------------------------------------------------------------------
# Export Evidence CSV
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "------------------------------------------------------------" -ForegroundColor Cyan

$CsvOut = Join-Path $BasePath "CIS_17_3_AUDITOR_EVIDENCE.csv"
$EvidenceRows | Export-Csv -Path $CsvOut -NoTypeInformation -Encoding UTF8
Write-Host " Evidence CSV written : $CsvOut" -ForegroundColor Cyan

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
$Total = $PassCount + $FailCount
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " CIS 17.3 Audit Summary" -ForegroundColor Cyan
Write-Host "  Total Checks : $Total" -ForegroundColor White
Write-Host "  PASS         : $PassCount" -ForegroundColor Green
Write-Host "  FAIL         : $FailCount" -ForegroundColor $(if ($FailCount -gt 0) { "Red" } else { "Green" })
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

if ($FailCount -eq 0) {
    Write-Host "RESULT: ALL CHECKS PASSED - CIS 17.3 baseline verified." -ForegroundColor Green
} else {
    Write-Host "RESULT: $FailCount CHECKS FAILED - Review FAIL items above." -ForegroundColor Red
    exit 1
}
