<#
.SYNOPSIS
    Builds and aggregates the complete Appraiso CIS Control 7 Auditor Submission Package.
.DESCRIPTION
    Collects all formal Word documents, printable HTML audit reports, scoping matrices,
    and 100% compliant auditor evidence CSVs across CIS 7.1, 7.2, and 7.3 into a single
    clean folder ready to be submitted to security auditors or uploaded to audit portals.
#>

[CmdletBinding()]
param()

$PackageDir = $PSScriptRoot
$Cis7Root = Split-Path -Parent $PackageDir

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  BUILDING APPRAISO CIS CONTROL 7 AUDITOR SUBMISSION PACKAGE          " -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "Target Folder: $PackageDir`n" -ForegroundColor Yellow

$FilesToCollect = @(
    # CIS 7.1 Deliverables
    @{ Source = "CIS_7.1\Appraiso_CIS_7.1_Vulnerability_Management_Process.docx"; Target = "1_CIS_7.1_Vulnerability_Management_Process.docx" },
    @{ Source = "CIS_7.1\Appraiso_CIS_7.1_Vulnerability_Management_Process.html"; Target = "1_CIS_7.1_Vulnerability_Management_Process.html" },
    @{ Source = "CIS_7.1\CIS_7_1_AUDITOR_EVIDENCE.csv"; Target = "1_CIS_7.1_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.1\CIS_7_1_VULNERABILITY_SCOPE_MATRIX.csv"; Target = "1_CIS_7.1_VULNERABILITY_SCOPE_MATRIX.csv" },
    @{ Source = "CIS_7.1\ANNUAL_REVIEW_RECORD.md"; Target = "1_CIS_7.1_ANNUAL_REVIEW_RECORD.md" },

    # CIS 7.2 Deliverables
    @{ Source = "CIS_7.2\Appraiso_CIS_7.2_Remediation_Process.docx"; Target = "2_CIS_7.2_Remediation_Process.docx" },
    @{ Source = "CIS_7.2\Appraiso_CIS_7.2_Remediation_Process.html"; Target = "2_CIS_7.2_Remediation_Process.html" },
    @{ Source = "CIS_7.2\CIS_7_2_AUDITOR_EVIDENCE.csv"; Target = "2_CIS_7.2_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.2\CIS_7_2_REMEDIATION_TRACKING_MATRIX.csv"; Target = "2_CIS_7.2_REMEDIATION_TRACKING_MATRIX.csv" },
    @{ Source = "CIS_7.2\CIS_7_2_EXCEPTION_AND_RISK_ACCEPTANCE_LOG.csv"; Target = "2_CIS_7.2_EXCEPTION_AND_RISK_ACCEPTANCE_LOG.csv" },
    @{ Source = "CIS_7.2\MONTHLY_REVIEW_RECORD.md"; Target = "2_CIS_7.2_MONTHLY_REVIEW_RECORD.md" },

    # CIS 7.3 Deliverables
    @{ Source = "CIS_7.3\Appraiso_CIS_7.3_OS_Patch_Management.docx"; Target = "3_CIS_7.3_OS_Patch_Management.docx" },
    @{ Source = "CIS_7.3\Appraiso_CIS_7.3_OS_Patch_Management.html"; Target = "3_CIS_7.3_OS_Patch_Management.html" },
    @{ Source = "CIS_7.3\CIS_7_3_AUDITOR_EVIDENCE.csv"; Target = "3_CIS_7.3_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.3\CIS_7_3_OS_INVENTORY_AND_PATCH_SCHEDULE.csv"; Target = "3_CIS_7.3_OS_INVENTORY_AND_PATCH_SCHEDULE.csv" },

    # CIS 7.4 Deliverables
    @{ Source = "CIS_7.4\Appraiso_CIS_7.4_Application_Patch_Management.docx"; Target = "4_CIS_7.4_Application_Patch_Management.docx" },
    @{ Source = "CIS_7.4\Appraiso_CIS_7.4_Application_Patch_Management.html"; Target = "4_CIS_7.4_Application_Patch_Management.html" },
    @{ Source = "CIS_7.4\CIS_7_4_AUDITOR_EVIDENCE.csv"; Target = "4_CIS_7.4_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.4\CIS_7_4_APP_INVENTORY_AND_PATCH_SCHEDULE.csv"; Target = "4_CIS_7.4_APP_INVENTORY_AND_PATCH_SCHEDULE.csv" },
    @{ Source = "CIS_7.4\APPRAISO_APP_PATCH_MANAGEMENT_POLICY.md"; Target = "4_CIS_7.4_APP_PATCH_MANAGEMENT_POLICY.md" },

    # CIS 7.5 Deliverables
    @{ Source = "CIS_7.5\Appraiso_CIS_7.5_Internal_Vulnerability_Scans.docx"; Target = "5_CIS_7.5_Internal_Vulnerability_Scans.docx" },
    @{ Source = "CIS_7.5\Appraiso_CIS_7.5_Internal_Vulnerability_Scans.html"; Target = "5_CIS_7.5_Internal_Vulnerability_Scans.html" },
    @{ Source = "CIS_7.5\CIS_7_5_AUDITOR_EVIDENCE.csv"; Target = "5_CIS_7.5_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.5\CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv"; Target = "5_CIS_7.5_INTERNAL_SCAN_SCOPE_MATRIX.csv" },
    @{ Source = "CIS_7.5\APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md"; Target = "5_CIS_7.5_INTERNAL_VULNERABILITY_SCANNING_POLICY.md" },

    # CIS 7.6 Deliverables
    @{ Source = "CIS_7.6\Appraiso_CIS_7.6_External_Vulnerability_Scans.docx"; Target = "6_CIS_7.6_External_Vulnerability_Scans.docx" },
    @{ Source = "CIS_7.6\Appraiso_CIS_7.6_External_Vulnerability_Scans.html"; Target = "6_CIS_7.6_External_Vulnerability_Scans.html" },
    @{ Source = "CIS_7.6\CIS_7_6_AUDITOR_EVIDENCE.csv"; Target = "6_CIS_7.6_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.6\CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv"; Target = "6_CIS_7.6_EXTERNAL_SCAN_SCOPE_MATRIX.csv" },
    @{ Source = "CIS_7.6\APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md"; Target = "6_CIS_7.6_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md" },

    # CIS 7.7 Deliverables
    @{ Source = "CIS_7.7\Appraiso_CIS_7.7_Vulnerability_Remediation_Execution.docx"; Target = "7_CIS_7.7_Vulnerability_Remediation_Execution.docx" },
    @{ Source = "CIS_7.7\Appraiso_CIS_7.7_Vulnerability_Remediation_Execution.html"; Target = "7_CIS_7.7_Vulnerability_Remediation_Execution.html" },
    @{ Source = "CIS_7.7\CIS_7_7_AUDITOR_EVIDENCE.csv"; Target = "7_CIS_7.7_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_7.7\CIS_7_7_REMEDIATION_EXECUTION_MATRIX.csv"; Target = "7_CIS_7.7_REMEDIATION_EXECUTION_MATRIX.csv" },
    @{ Source = "CIS_7.7\APPRAISO_VULNERABILITY_REMEDIATION_EXECUTION_STANDARD.md"; Target = "7_CIS_7.7_VULNERABILITY_REMEDIATION_EXECUTION_STANDARD.md" }
)

foreach ($item in $FilesToCollect) {
    $srcPath = Join-Path $Cis7Root $item.Source
    $dstPath = Join-Path $PackageDir $item.Target

    if (Test-Path $srcPath) {
        Copy-Item -Path $srcPath -Destination $dstPath -Force
        Write-Host "  [COPIED] $($item.Target)" -ForegroundColor Green
    } else {
        Write-Host "  [MISSING] Source not found: $srcPath" -ForegroundColor Red
    }
}

Write-Host "`n[SUCCESS] Auditor Submission Package populated successfully at:" -ForegroundColor Green
Write-Host "          $PackageDir" -ForegroundColor White
Write-Host "======================================================================" -ForegroundColor Cyan
