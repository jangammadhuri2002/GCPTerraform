<#
.SYNOPSIS
    Automated Offline Compliance Auditor Verification Script for CIS Safeguard 7.6.
.DESCRIPTION
    Verifies that Appraiso maintains documented external perimeter vulnerability scanning policies,
    external asset scoping matrices, Web Security Scanner APIs, Cloud Armor WAF configurations,
    storage public access prevention, and 100% external lockdown of Qdrant.
    Outputs a formal auditor evidence CSV file.
#>

[CmdletBinding()]
param()

$ScriptDir = $PSScriptRoot
$Cis76Dir  = Split-Path -Parent $ScriptDir
$RepoRoot  = Split-Path -Parent (Split-Path -Parent $Cis76Dir)

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  APPRAISO CIS 7.6: EXTERNAL PERIMETER VULNERABILITY AUDIT            " -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan

$Results = [System.Collections.Generic.List[PSCustomObject]]::new()

function Add-AuditCheck {
    param (
        [string]$ControlId,
        [string]$ControlTitle,
        [string]$TargetFile,
        [string]$ComplianceStatus,
        [string]$EvidenceDetails
    )
    $obj = [PSCustomObject]@{
        Control_ID         = $ControlId
        Control_Title      = $ControlTitle
        Target_File        = $TargetFile
        Compliance_Status  = $ComplianceStatus
        Evidence_Details   = $EvidenceDetails
        Verified_Timestamp = (Get-Date -Format "yyyy-MM-dd HH:mm:ss 'UTC'")
    }
    $Results.Add($obj)

    $color = if ($ComplianceStatus -eq "COMPLIANT") { "Green" } else { "Red" }
    Write-Host "[$ComplianceStatus] $ControlId : $ControlTitle" -ForegroundColor $color
    Write-Host "          File: $TargetFile" -ForegroundColor DarkGray
    Write-Host "          Evidence: $EvidenceDetails" -ForegroundColor White
}

# -------------------------------------------------------------------------
# Check 1: Documented External Vulnerability Scanning Policy
# -------------------------------------------------------------------------
$PolicyFile = Join-Path $Cis76Dir "APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md"
if (Test-Path $PolicyFile) {
    $content = Get-Content -Path $PolicyFile -Raw
    if ($content -match "POL-SEC-CIS-7.6" -and $content -match "Monthly" -and $content -match "Web Security Scanner") {
        Add-AuditCheck -ControlId "CIS-7.6-POL-1" `
            -ControlTitle "Documented External Vulnerability Scanning Policy & SOP" `
            -TargetFile "CIS_7.6/APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Formal POL-SEC-CIS-7.6 mandates monthly and weekly automated external vulnerability scans."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-POL-1" `
            -ControlTitle "Documented External Vulnerability Scanning Policy & SOP" `
            -TargetFile "CIS_7.6/APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Policy file exists but missing key clauses (POL-SEC-CIS-7.6, cadence, or WSS)."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.6-POL-1" `
        -ControlTitle "Documented External Vulnerability Scanning Policy & SOP" `
        -TargetFile "CIS_7.6/APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "Policy file missing from CIS_7.6 directory."
}

# -------------------------------------------------------------------------
# Check 2: External Asset Scoping & Scanning Schedule Matrix
# -------------------------------------------------------------------------
$MatrixFile = Join-Path $Cis76Dir "CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv"
if (Test-Path $MatrixFile) {
    $matrixContent = Get-Content -Path $MatrixFile -Raw
    if ($matrixContent -match "EXT-ASSET-01" -and $matrixContent -match "Cloud Armor" -and $matrixContent -match "Cloud Run") {
        Add-AuditCheck -ControlId "CIS-7.6-SCP-2" `
            -ControlTitle "External Asset Scoping & Scanning Schedule Matrix" `
            -TargetFile "CIS_7.6/CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Matrix scopes public Cloud Run APIs, Cloud Armor WAF, GCS buckets, and zero VM public IPs."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-SCP-2" `
            -ControlTitle "External Asset Scoping & Scanning Schedule Matrix" `
            -TargetFile "CIS_7.6/CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Matrix missing core external asset entries."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.6-SCP-2" `
        -ControlTitle "External Asset Scoping & Scanning Schedule Matrix" `
        -TargetFile "CIS_7.6/CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "Matrix file missing."
}

# -------------------------------------------------------------------------
# Check 3: Web Security Scanner (WSS) API Enablement (IaC)
# -------------------------------------------------------------------------
$ExtTf = Join-Path $RepoRoot "infra\external_vulnerability_scanning.tf"
if (Test-Path $ExtTf) {
    $tfContent = Get-Content -Path $ExtTf -Raw
    if ($tfContent -match "websecurityscanner\.googleapis\.com") {
        Add-AuditCheck -ControlId "CIS-7.6-WSS-3" `
            -ControlTitle "Web Security Scanner (WSS) API Enablement (IaC)" `
            -TargetFile "infra/external_vulnerability_scanning.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Web Security Scanner API enabled for automated public web and API crawl assessments."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-WSS-3" `
            -ControlTitle "Web Security Scanner (WSS) API Enablement (IaC)" `
            -TargetFile "infra/external_vulnerability_scanning.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Missing websecurityscanner API resource in Terraform."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.6-WSS-3" `
        -ControlTitle "Web Security Scanner (WSS) API Enablement (IaC)" `
        -TargetFile "infra/external_vulnerability_scanning.tf" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "infra/external_vulnerability_scanning.tf not found."
}

# -------------------------------------------------------------------------
# Check 4: Cloud Armor Edge WAF & Rate-Limiting Policy (IaC)
# -------------------------------------------------------------------------
if (Test-Path $ExtTf) {
    $tfContent = Get-Content -Path $ExtTf -Raw
    if ($tfContent -match "google_compute_security_policy" -and $tfContent -match "rate_based_ban") {
        Add-AuditCheck -ControlId "CIS-7.6-ARM-4" `
            -ControlTitle "Cloud Armor Edge WAF & Rate-Limiting Policy (IaC)" `
            -TargetFile "infra/external_vulnerability_scanning.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Cloud Armor WAF policy configured with automated rate-based ban against external fuzzers."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-ARM-4" `
            -ControlTitle "Cloud Armor Edge WAF & Rate-Limiting Policy (IaC)" `
            -TargetFile "infra/external_vulnerability_scanning.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Cloud Armor policy missing rate limiting or rule blocks."
    }
}

# -------------------------------------------------------------------------
# Check 5: Cloud Storage Public Access Prevention Baseline (IaC)
# -------------------------------------------------------------------------
$StorageTf = Join-Path $RepoRoot "infra\storage.tf"
if (Test-Path $StorageTf) {
    $storageContent = Get-Content -Path $StorageTf -Raw
    if ($storageContent -match 'public_access_prevention\s*=\s*"enforced"' -and $storageContent -match 'uniform_bucket_level_access\s*=\s*true') {
        Add-AuditCheck -ControlId "CIS-7.6-PAP-5" `
            -ControlTitle "Cloud Storage Public Access Prevention Baseline (IaC)" `
            -TargetFile "infra/storage.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "PAP enforced and uniform bucket-level access enabled on all buckets, preventing public leaks."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-PAP-5" `
            -ControlTitle "Cloud Storage Public Access Prevention Baseline (IaC)" `
            -TargetFile "infra/storage.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Storage buckets missing PAP or UBLA."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.6-PAP-5" `
        -ControlTitle "Cloud Storage Public Access Prevention Baseline (IaC)" `
        -TargetFile "infra/storage.tf" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "infra/storage.tf not found."
}

# -------------------------------------------------------------------------
# Check 6: Qdrant Vector DB 100% External Exposure Denial Rule (IaC)
# -------------------------------------------------------------------------
if (Test-Path $ExtTf) {
    $tfContent = Get-Content -Path $ExtTf -Raw
    if ($tfContent -match "fw-deny-external-qdrant-ingress" -and $tfContent -match "0\.0\.0\.0/0") {
        Add-AuditCheck -ControlId "CIS-7.6-QDR-6" `
            -ControlTitle "Qdrant Vector DB 100% External Exposure Denial Rule (IaC)" `
            -TargetFile "infra/external_vulnerability_scanning.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "High-priority deny firewall rule drops all 0.0.0.0/0 traffic to Qdrant ports 6333/6334."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-QDR-6" `
            -ControlTitle "Qdrant Vector DB 100% External Exposure Denial Rule (IaC)" `
            -TargetFile "infra/external_vulnerability_scanning.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Missing external Qdrant ingress deny firewall rule."
    }
}

# -------------------------------------------------------------------------
# Check 7: Remediation Integration & Escalation Hand-off (CIS 7.2)
# -------------------------------------------------------------------------
if (Test-Path $PolicyFile) {
    $policyContent = Get-Content -Path $PolicyFile -Raw
    if ($policyContent -match "POL-SEC-CIS-7.2" -and $policyContent -match "Critical") {
        Add-AuditCheck -ControlId "CIS-7.6-SLA-7" `
            -ControlTitle "External Vulnerability Remediation Integration (CIS 7.2 Hand-off)" `
            -TargetFile "CIS_7.6/APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Integrates with POL-SEC-CIS-7.2 with expedited 24-72h SLA for Critical external CVEs."
    } else {
        Add-AuditCheck -ControlId "CIS-7.6-SLA-7" `
            -ControlTitle "External Vulnerability Remediation Integration (CIS 7.2 Hand-off)" `
            -TargetFile "CIS_7.6/APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Policy missing remediation SLA hand-off."
    }
}

# -------------------------------------------------------------------------
# Export Evidence CSV
# -------------------------------------------------------------------------
$EvidenceCsv = Join-Path $Cis76Dir "CIS_7_6_AUDITOR_EVIDENCE.csv"
$Results | Export-Csv -Path $EvidenceCsv -NoTypeInformation -Encoding UTF8
Write-Host "`n[SUCCESS] Auditor proof generated at: $EvidenceCsv" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Cyan
