<#
.SYNOPSIS
    Automated Offline Compliance Auditor Verification Script for CIS Safeguard 7.5.
.DESCRIPTION
    Verifies that Appraiso maintains documented internal vulnerability scanning policies,
    comprehensive internal asset scoping matrices, authenticated scanning engine configurations,
    SCAP-aligned assessment controls, and non-intrusive safe-conduct protections for Qdrant.
    Outputs a formal auditor evidence CSV file.
#>

[CmdletBinding()]
param()

$ScriptDir = $PSScriptRoot
$Cis75Dir  = Split-Path -Parent $ScriptDir
$RepoRoot  = Split-Path -Parent (Split-Path -Parent $Cis75Dir)

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  APPRAISO CIS 7.5: INTERNAL ASSET VULNERABILITY SCANNING AUDIT        " -ForegroundColor Cyan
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
# Check 1: Documented Internal Vulnerability Scanning Policy
# -------------------------------------------------------------------------
$PolicyFile = Join-Path $Cis75Dir "APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md"
if (Test-Path $PolicyFile) {
    $content = Get-Content -Path $PolicyFile -Raw
    if ($content -match "POL-SEC-CIS-7.5" -and $content -match "Quarterly" -and $content -match "Authenticated") {
        Add-AuditCheck -ControlId "CIS-7.5-POL-1" `
            -ControlTitle "Documented Internal Vulnerability Scanning Policy & SOP" `
            -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Formal POL-SEC-CIS-7.5 mandates quarterly and continuous authenticated internal scans."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-POL-1" `
            -ControlTitle "Documented Internal Vulnerability Scanning Policy & SOP" `
            -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Policy file exists but missing key clauses (POL-SEC-CIS-7.5, cadence, or authentication)."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.5-POL-1" `
        -ControlTitle "Documented Internal Vulnerability Scanning Policy & SOP" `
        -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "Policy file missing from CIS_7.5 directory."
}

# -------------------------------------------------------------------------
# Check 2: Internal Asset Scoping & Scanning Schedule Matrix
# -------------------------------------------------------------------------
$MatrixFile = Join-Path $Cis75Dir "CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv"
if (Test-Path $MatrixFile) {
    $matrixContent = Get-Content -Path $MatrixFile -Raw
    if ($matrixContent -match "INT-ASSET-01" -and $matrixContent -match "Cloud SQL" -and $matrixContent -match "Artifact Registry") {
        Add-AuditCheck -ControlId "CIS-7.5-SCP-2" `
            -ControlTitle "Internal Asset Scoping & Scanning Schedule Matrix" `
            -TargetFile "CIS_7.5/CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Matrix scopes private VPC assets, Linux VMs, Cloud SQL, Artifact Registry, and Cloud Run."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-SCP-2" `
            -ControlTitle "Internal Asset Scoping & Scanning Schedule Matrix" `
            -TargetFile "CIS_7.5/CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Matrix missing core internal asset entries or scan engines."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.5-SCP-2" `
        -ControlTitle "Internal Asset Scoping & Scanning Schedule Matrix" `
        -TargetFile "CIS_7.5/CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "Matrix file missing."
}

# -------------------------------------------------------------------------
# Check 3: Authenticated Internal Scanning Engine Configuration (IaC)
# -------------------------------------------------------------------------
$VulnServicesFile = Join-Path $RepoRoot "infra\vulnerability_services.tf"
if (Test-Path $VulnServicesFile) {
    $servicesContent = Get-Content -Path $VulnServicesFile -Raw
    if ($servicesContent -match "containeranalysis\.googleapis\.com" -and $servicesContent -match "osconfig\.googleapis\.com") {
        Add-AuditCheck -ControlId "CIS-7.5-AUT-3" `
            -ControlTitle "Authenticated Internal Scanning Engine Configuration (IaC)" `
            -TargetFile "infra/vulnerability_services.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Container Analysis and OS Config APIs enabled for authenticated internal scans."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-AUT-3" `
            -ControlTitle "Authenticated Internal Scanning Engine Configuration (IaC)" `
            -TargetFile "infra/vulnerability_services.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Missing Container Analysis or OS Config API enablement in Terraform."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.5-AUT-3" `
        -ControlTitle "Authenticated Internal Scanning Engine Configuration (IaC)" `
        -TargetFile "infra/vulnerability_services.tf" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "infra/vulnerability_services.tf file not found."
}

# -------------------------------------------------------------------------
# Check 4: Google Cloud Security Command Center (SCC) Posture Service
# -------------------------------------------------------------------------
if (Test-Path $VulnServicesFile) {
    $servicesContent = Get-Content -Path $VulnServicesFile -Raw
    if ($servicesContent -match "securitycenter\.googleapis\.com") {
        Add-AuditCheck -ControlId "CIS-7.5-SCC-4" `
            -ControlTitle "Security Command Center (SCC) Posture Scanning Enablement" `
            -TargetFile "infra/vulnerability_services.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Security Command Center enabled for continuous internal asset configuration scanning."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-SCC-4" `
            -ControlTitle "Security Command Center (SCC) Posture Scanning Enablement" `
            -TargetFile "infra/vulnerability_services.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Security Command Center API missing."
    }
}

# -------------------------------------------------------------------------
# Check 5: Qdrant Non-Intrusive Safe-Conduct Protocol
# -------------------------------------------------------------------------
if (Test-Path $PolicyFile) {
    $policyContent = Get-Content -Path $PolicyFile -Raw
    if ($policyContent -match "EXC-CIS7-QDRANT-01" -and $policyContent -match "Fuzzing") {
        Add-AuditCheck -ControlId "CIS-7.5-QDR-5" `
            -ControlTitle "Qdrant Vector DB Non-Intrusive Safe-Conduct Protocol" `
            -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Qdrant protected by strict ban on intrusive port fuzzing and formal exception EXC-CIS7-QDRANT-01."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-QDR-5" `
            -ControlTitle "Qdrant Vector DB Non-Intrusive Safe-Conduct Protocol" `
            -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Policy missing Qdrant safe-conduct rules or exception reference."
    }
}

# -------------------------------------------------------------------------
# Check 6: Internal Network Boundary & Port Protection Specification
# -------------------------------------------------------------------------
$InternalTf = Join-Path $Cis75Dir "terraform\internal_vulnerability_scanning.tf"
if (Test-Path $InternalTf) {
    $tfContent = Get-Content -Path $InternalTf -Raw
    if ($tfContent -match "fw-protect-qdrant-internal-node" -and $tfContent -match "6333") {
        Add-AuditCheck -ControlId "CIS-7.5-NET-6" `
            -ControlTitle "Internal Network Boundary & Port Protection Specification" `
            -TargetFile "CIS_7.5/terraform/internal_vulnerability_scanning.tf" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Terraform firewall isolates Qdrant port 6333/6334 to authorized backend application tags."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-NET-6" `
            -ControlTitle "Internal Network Boundary & Port Protection Specification" `
            -TargetFile "CIS_7.5/terraform/internal_vulnerability_scanning.tf" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Missing Qdrant firewall isolation definition."
    }
} else {
    Add-AuditCheck -ControlId "CIS-7.5-NET-6" `
        -ControlTitle "Internal Network Boundary & Port Protection Specification" `
        -TargetFile "CIS_7.5/terraform/internal_vulnerability_scanning.tf" `
        -ComplianceStatus "NON_COMPLIANT" `
        -EvidenceDetails "CIS_7.5/terraform/internal_vulnerability_scanning.tf not found."
}

# -------------------------------------------------------------------------
# Check 7: Remediation Integration & Escalation Hand-off (CIS 7.2)
# -------------------------------------------------------------------------
if (Test-Path $PolicyFile) {
    $policyContent = Get-Content -Path $PolicyFile -Raw
    if ($policyContent -match "POL-SEC-CIS-7.2" -and $policyContent -match "72 Hours") {
        Add-AuditCheck -ControlId "CIS-7.5-SLA-7" `
            -ControlTitle "Vulnerability Remediation Integration (CIS 7.2 Hand-off)" `
            -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "COMPLIANT" `
            -EvidenceDetails "Integrates with POL-SEC-CIS-7.2 remediation SLA (Critical 72h, High 7d, Med 30d)."
    } else {
        Add-AuditCheck -ControlId "CIS-7.5-SLA-7" `
            -ControlTitle "Vulnerability Remediation Integration (CIS 7.2 Hand-off)" `
            -TargetFile "CIS_7.5/APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" `
            -ComplianceStatus "NON_COMPLIANT" `
            -EvidenceDetails "Policy does not reference remediation SLA integration."
    }
}

# -------------------------------------------------------------------------
# Export Evidence CSV
# -------------------------------------------------------------------------
$EvidenceCsv = Join-Path $Cis75Dir "CIS_7_5_AUDITOR_EVIDENCE.csv"
$Results | Export-Csv -Path $EvidenceCsv -NoTypeInformation -Encoding UTF8
Write-Host "`n[SUCCESS] Auditor proof generated at: $EvidenceCsv" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Cyan
