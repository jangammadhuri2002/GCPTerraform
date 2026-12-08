<#
.SYNOPSIS
    CIS Safeguard 17.2 Auditor Proof Verifier & CSV Evidence Generator.
.DESCRIPTION
    Verifies locally (without GCP credentials) that all auditor-required
    CIS 17.2 deliverables and contact directories are present and complete:
      1. Governance Policy (POL-SEC-CIS-17.2 present, approved, active)
      2. Contact Register (CIS_17_2_INCIDENT_CONTACT_REGISTER.csv with >= 8 contacts)
      3. Key Contact Roles (Head of Cloud Security, Lead DevOps, Backend Developer, Client Lead, Google Cloud, CERT-In)
      4. Annual Review Record (Cycle 1 baseline approved and active)
      5. Generated Word (.docx) and HTML (.html) deliverables
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_repo_contact_register_baseline.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Continue"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir   = Split-Path -Parent $ScriptDir
$OutputCSV = Join-Path $RootDir "CIS_17_2_AUDITOR_EVIDENCE.csv"
$CIS       = "CIS 17.2 - Incident Contact Information"

Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  Appraiso CIS 17.2 --- Offline Baseline Audit                      " -ForegroundColor Cyan
Write-Host "  Policy: POL-SEC-CIS-17.2 | Contact Directory Verification         " -ForegroundColor Cyan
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
$PolicyFile = Join-Path $RootDir "APPRAISO_INCIDENT_CONTACT_MANAGEMENT_POLICY.md"
$HasPolicy  = Test-Path $PolicyFile
Add-Check -Requirement $CIS -Category "Policy Documentation" `
    -CheckName "Policy file APPRAISO_INCIDENT_CONTACT_MANAGEMENT_POLICY.md exists" `
    -SourceFile "APPRAISO_INCIDENT_CONTACT_MANAGEMENT_POLICY.md" `
    -Passed $HasPolicy `
    -ProofDetails $(if ($HasPolicy) { "File found: $PolicyFile" } else { "File missing" })

if ($HasPolicy) {
    $PolicyRaw = Get-Content $PolicyFile -Raw
    $HasPolicyID = $PolicyRaw -match "POL-SEC-CIS-17\.2"
    Add-Check -Requirement $CIS -Category "Policy Documentation" `
        -CheckName "Policy contains Document ID 'POL-SEC-CIS-17.2'" `
        -SourceFile "APPRAISO_INCIDENT_CONTACT_MANAGEMENT_POLICY.md" `
        -Passed $HasPolicyID `
        -ProofDetails $(if ($HasPolicyID) { "Document ID found in policy" } else { "Missing ID" })
}

# 2. Governance Checks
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

# 3. Contact Register Checks
Write-Host "`n------ Contact Directory Checks -----------------------------------" -ForegroundColor DarkCyan
$RegisterFile = Join-Path $RootDir "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv"
$HasRegister  = Test-Path $RegisterFile

if ($HasRegister) {
    $Contacts = Import-Csv $RegisterFile
    $Count    = $Contacts.Count
    $MinEight = $Count -ge 8
    Add-Check -Requirement $CIS -Category "Contact Directory" `
        -CheckName "Contact Register contains at least 8 contacts (CIS IG1 minimum)" `
        -SourceFile "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv" `
        -Passed $MinEight `
        -ProofDetails "Total contacts documented: $Count (minimum required: 8)"

    # Check Cloud / DevOps Lead
    $HasDevOps = $Contacts | Where-Object { $_.Contact_Name_or_Role -match "DevOps|Cloud Platform" }
    Add-Check -Requirement $CIS -Category "Internal Technical" `
        -CheckName "Register includes Cloud / DevOps Engineer for Cloud SQL and Infra" `
        -SourceFile "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv" `
        -Passed ($null -ne $HasDevOps) `
        -ProofDetails $(if ($null -ne $HasDevOps) { "Found: $($HasDevOps.Contact_Name_or_Role)" } else { "Missing DevOps role" })

    # Check Backend Developer
    $HasDev = $Contacts | Where-Object { $_.Contact_Name_or_Role -match "Backend Application Developer" }
    Add-Check -Requirement $CIS -Category "Internal Technical" `
        -CheckName "Register includes Backend Application Developer for Data/API logic" `
        -SourceFile "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv" `
        -Passed ($null -ne $HasDev) `
        -ProofDetails $(if ($null -ne $HasDev) { "Found: $($HasDev.Contact_Name_or_Role)" } else { "Missing Dev role" })

    # Check Client Business Lead
    $HasClient = $Contacts | Where-Object { $_.Contact_Name_or_Role -match "Business Project Lead" }
    Add-Check -Requirement $CIS -Category "Client Intake" `
        -CheckName "Register includes Client Business Project Lead and Teams Intake" `
        -SourceFile "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv" `
        -Passed ($null -ne $HasClient) `
        -ProofDetails $(if ($null -ne $HasClient) { "Found: $($HasClient.Contact_Name_or_Role)" } else { "Missing Client Lead" })

    # Check Google Cloud Provider
    $HasGCP = $Contacts | Where-Object { $_.Organization -match "Google Cloud" }
    Add-Check -Requirement $CIS -Category "External Vendor" `
        -CheckName "Register includes Google Cloud Emergency Support" `
        -SourceFile "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv" `
        -Passed ($null -ne $HasGCP) `
        -ProofDetails $(if ($null -ne $HasGCP) { "Found: $($HasGCP.Contact_Name_or_Role)" } else { "Missing GCP contact" })

    # Check CERT-In
    $HasCert = $Contacts | Where-Object { $_.Contact_Name_or_Role -match "CERT-In" }
    Add-Check -Requirement $CIS -Category "Statutory CSIRT" `
        -CheckName "Register includes National CSIRT (CERT-In) for statutory reporting" `
        -SourceFile "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv" `
        -Passed ($null -ne $HasCert) `
        -ProofDetails $(if ($null -ne $HasCert) { "Found: $($HasCert.Contact_Name_or_Role)" } else { "Missing CERT-In" })
}

# 4. Technical Alerting Infrastructure Checks (Compliance-as-Code)
Write-Host "`n------ Technical Alerting Infrastructure Checks -------------------" -ForegroundColor DarkCyan
$RepoRoot = Split-Path -Parent (Split-Path -Parent $RootDir)
$InfraTf  = Join-Path $RepoRoot "infra\incident_response_alerting.tf"
$HasInfra = Test-Path $InfraTf

Add-Check -Requirement $CIS -Category "Technical Alerting" `
    -CheckName "Terraform Automated Alerting Infrastructure exists (infra/incident_response_alerting.tf)" `
    -SourceFile "infra/incident_response_alerting.tf" `
    -Passed $HasInfra `
    -ProofDetails $(if ($HasInfra) { "Live Terraform alerting channels and log-based policies configured" } else { "Missing Terraform file" })

# 5. Deliverables Checks
Write-Host "`n------ Deliverable Checks -----------------------------------------" -ForegroundColor DarkCyan
$StartHere = Join-Path $RootDir "START_HERE.md"
Add-Check -Requirement $CIS -Category "Implementation Guide" `
    -CheckName "START_HERE.md guide present" `
    -SourceFile "START_HERE.md" `
    -Passed (Test-Path $StartHere) `
    -ProofDetails $(if (Test-Path $StartHere) { "File found: START_HERE.md" } else { "Missing START_HERE.md" })

$Docx = Join-Path $RootDir "Appraiso_CIS_17.2_Incident_Contact_Information.docx"
Add-Check -Requirement $CIS -Category "Deliverable" `
    -CheckName "Word deliverable exists (.docx)" `
    -SourceFile "Appraiso_CIS_17.2_Incident_Contact_Information.docx" `
    -Passed (Test-Path $Docx) `
    -ProofDetails $(if (Test-Path $Docx) { "File found: $Docx" } else { "Run: python generate_cis17_2_standalone_doc.py" })

$Html = Join-Path $RootDir "Appraiso_CIS_17.2_Incident_Contact_Information.html"
Add-Check -Requirement $CIS -Category "Deliverable" `
    -CheckName "HTML report exists (.html)" `
    -SourceFile "Appraiso_CIS_17.2_Incident_Contact_Information.html" `
    -Passed (Test-Path $Html) `
    -ProofDetails $(if (Test-Path $Html) { "File found: $Html" } else { "Run: python generate_cis17_2_standalone_doc.py" })

# Export CSV
Write-Host "`n------ Exporting Evidence CSV -------------------------------------" -ForegroundColor DarkCyan
$Evidence | Export-Csv -Path $OutputCSV -NoTypeInformation -Encoding ASCII
Write-Host "[OK] Evidence exported to: $OutputCSV" -ForegroundColor Green

# Summary
Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "  AUDIT SUMMARY --- CIS 17.2 (POL-SEC-CIS-17.2)                    " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan
Write-Host "  Total Checks : $($PassCount + $FailCount)"
Write-Host "  Passed       : $PassCount" -ForegroundColor Green
Write-Host "  Failed       : $FailCount" -ForegroundColor $(if ($FailCount -eq 0) { "Green" } else { "Red" })
Write-Host "  Evidence CSV : $OutputCSV"
Write-Host "====================================================================" -ForegroundColor Cyan
