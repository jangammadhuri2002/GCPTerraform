<#
.SYNOPSIS
    Builds and aggregates the complete Appraiso CIS Control 15 Auditor Submission Package.
.DESCRIPTION
    Collects all formal Word documents, printable HTML audit reports, inventory registers,
    classification scoring matrices, contract schedules, SOC 2 assessment registers, SLA monitoring logs,
    and 100% compliant auditor evidence CSVs across CIS 15.1 through 15.7 into a single unified folder.
#>

[CmdletBinding()]
param()

$PackageDir = $PSScriptRoot
$Cis15Root = Split-Path -Parent $PackageDir

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  BUILDING APPRAISO CIS CONTROL 15 AUDITOR SUBMISSION PACKAGE         " -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "Target Folder: $PackageDir`n" -ForegroundColor Yellow

$FilesToCollect = @(
    # CIS 15.1 Deliverables
    @{ Source = "CIS_15.1\Appraiso_CIS_15.1_Service_Provider_Inventory_and_Management.docx"; Target = "1_CIS_15.1_Service_Provider_Inventory.docx" },
    @{ Source = "CIS_15.1\Appraiso_CIS_15.1_Service_Provider_Inventory_and_Management.html"; Target = "1_CIS_15.1_Service_Provider_Inventory.html" },
    @{ Source = "CIS_15.1\CIS_15_1_AUDITOR_EVIDENCE.csv"; Target = "1_CIS_15.1_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.1\CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv"; Target = "1_CIS_15.1_SERVICE_PROVIDER_INVENTORY.csv" },
    @{ Source = "CIS_15.1\ANNUAL_REVIEW_RECORD.md"; Target = "1_CIS_15.1_ANNUAL_REVIEW_RECORD.md" },
    @{ Source = "CIS_15.1\APPRAISO_SERVICE_PROVIDER_MANAGEMENT_POLICY.md"; Target = "1_CIS_15.1_MANAGEMENT_POLICY.md" },

    # CIS 15.2 Deliverables
    @{ Source = "CIS_15.2\Appraiso_CIS_15.2_Service_Provider_Management_Policy.docx"; Target = "2_CIS_15.2_Service_Provider_Management_Policy.docx" },
    @{ Source = "CIS_15.2\Appraiso_CIS_15.2_Service_Provider_Management_Policy.html"; Target = "2_CIS_15.2_Service_Provider_Management_Policy.html" },
    @{ Source = "CIS_15.2\CIS_15_2_AUDITOR_EVIDENCE.csv"; Target = "2_CIS_15.2_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.2\CIS_15_2_POLICY_LIFECYCLE_MAPPING.csv"; Target = "2_CIS_15.2_POLICY_LIFECYCLE_MAPPING.csv" },
    @{ Source = "CIS_15.2\APPRAISO_SERVICE_PROVIDER_MANAGEMENT_POLICY_MASTER.md"; Target = "2_CIS_15.2_POLICY_MASTER.md" },
    @{ Source = "CIS_15.2\ANNUAL_POLICY_REVIEW_RECORD.md"; Target = "2_CIS_15.2_ANNUAL_REVIEW_RECORD.md" },

    # CIS 15.3 Deliverables
    @{ Source = "CIS_15.3\Appraiso_CIS_15.3_Service_Provider_Classification.docx"; Target = "3_CIS_15.3_Service_Provider_Classification.docx" },
    @{ Source = "CIS_15.3\Appraiso_CIS_15.3_Service_Provider_Classification.html"; Target = "3_CIS_15.3_Service_Provider_Classification.html" },
    @{ Source = "CIS_15.3\CIS_15_3_AUDITOR_EVIDENCE.csv"; Target = "3_CIS_15.3_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.3\CIS_15_3_SERVICE_PROVIDER_CLASSIFICATION_MATRIX.csv"; Target = "3_CIS_15.3_SERVICE_PROVIDER_CLASSIFICATION_MATRIX.csv" },
    @{ Source = "CIS_15.3\APPRAISO_SERVICE_PROVIDER_CLASSIFICATION_METHODOLOGY.md"; Target = "3_CIS_15.3_CLASSIFICATION_METHODOLOGY.md" },
    @{ Source = "CIS_15.3\ANNUAL_CLASSIFICATION_REVIEW_RECORD.md"; Target = "3_CIS_15.3_ANNUAL_REVIEW_RECORD.md" },

    # CIS 15.4 Deliverables
    @{ Source = "CIS_15.4\Appraiso_CIS_15.4_Contract_Security_Requirements.docx"; Target = "4_CIS_15.4_Contract_Security_Requirements.docx" },
    @{ Source = "CIS_15.4\Appraiso_CIS_15.4_Contract_Security_Requirements.html"; Target = "4_CIS_15.4_Contract_Security_Requirements.html" },
    @{ Source = "CIS_15.4\CIS_15_4_AUDITOR_EVIDENCE.csv"; Target = "4_CIS_15.4_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.4\CIS_15_4_CONTRACT_SECURITY_CLAUSES_MATRIX.csv"; Target = "4_CIS_15.4_CONTRACT_SECURITY_CLAUSES_MATRIX.csv" },
    @{ Source = "CIS_15.4\APPRAISO_SECURITY_CONTRACT_REQUIREMENTS_POLICY.md"; Target = "4_CIS_15.4_CONTRACT_POLICY.md" },
    @{ Source = "CIS_15.4\ANNUAL_CONTRACT_REVIEW_RECORD.md"; Target = "4_CIS_15.4_ANNUAL_REVIEW_RECORD.md" },

    # CIS 15.5 Deliverables
    @{ Source = "CIS_15.5\Appraiso_CIS_15.5_Service_Provider_Assessments.docx"; Target = "5_CIS_15.5_Service_Provider_Assessments.docx" },
    @{ Source = "CIS_15.5\Appraiso_CIS_15.5_Service_Provider_Assessments.html"; Target = "5_CIS_15.5_Service_Provider_Assessments.html" },
    @{ Source = "CIS_15.5\CIS_15_5_AUDITOR_EVIDENCE.csv"; Target = "5_CIS_15.5_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.5\CIS_15_5_PROVIDER_ASSESSMENT_AND_SOC2_REGISTER.csv"; Target = "5_CIS_15.5_PROVIDER_ASSESSMENT_AND_SOC2_REGISTER.csv" },
    @{ Source = "CIS_15.5\APPRAISO_SERVICE_PROVIDER_ASSESSMENT_PROCEDURE.md"; Target = "5_CIS_15.5_ASSESSMENT_PROCEDURE.md" },
    @{ Source = "CIS_15.5\ANNUAL_ASSESSMENT_CYCLE_RECORD.md"; Target = "5_CIS_15.5_ANNUAL_REVIEW_RECORD.md" },

    # CIS 15.6 Deliverables
    @{ Source = "CIS_15.6\Appraiso_CIS_15.6_Service_Provider_Monitoring.docx"; Target = "6_CIS_15.6_Service_Provider_Monitoring.docx" },
    @{ Source = "CIS_15.6\Appraiso_CIS_15.6_Service_Provider_Monitoring.html"; Target = "6_CIS_15.6_Service_Provider_Monitoring.html" },
    @{ Source = "CIS_15.6\CIS_15_6_AUDITOR_EVIDENCE.csv"; Target = "6_CIS_15.6_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.6\CIS_15_6_PROVIDER_MONITORING_AND_SLA_LOG.csv"; Target = "6_CIS_15.6_PROVIDER_MONITORING_AND_SLA_LOG.csv" },
    @{ Source = "CIS_15.6\APPRAISO_SERVICE_PROVIDER_MONITORING_POLICY.md"; Target = "6_CIS_15.6_MONITORING_POLICY.md" },
    @{ Source = "CIS_15.6\ANNUAL_MONITORING_REVIEW_RECORD.md"; Target = "6_CIS_15.6_ANNUAL_REVIEW_RECORD.md" },

    # CIS 15.7 Deliverables
    @{ Source = "CIS_15.7\Appraiso_CIS_15.7_Service_Provider_Decommissioning.docx"; Target = "7_CIS_15.7_Service_Provider_Decommissioning.docx" },
    @{ Source = "CIS_15.7\Appraiso_CIS_15.7_Service_Provider_Decommissioning.html"; Target = "7_CIS_15.7_Service_Provider_Decommissioning.html" },
    @{ Source = "CIS_15.7\CIS_15_7_AUDITOR_EVIDENCE.csv"; Target = "7_CIS_15.7_AUDITOR_EVIDENCE.csv" },
    @{ Source = "CIS_15.7\CIS_15_7_DECOMMISSIONING_EXECUTION_LOG.csv"; Target = "7_CIS_15.7_DECOMMISSIONING_EXECUTION_LOG.csv" },
    @{ Source = "CIS_15.7\APPRAISO_SERVICE_PROVIDER_DECOMMISSIONING_SOP.md"; Target = "7_CIS_15.7_DECOMMISSIONING_SOP.md" }
)

$copiedCount = 0
foreach ($item in $FilesToCollect) {
    $srcPath = Join-Path $Cis15Root $item.Source
    $dstPath = Join-Path $PackageDir $item.Target
    
    if (Test-Path $srcPath) {
        Copy-Item -Path $srcPath -Destination $dstPath -Force
        Write-Host "[COLLECTED] $($item.Target)" -ForegroundColor Green
        $copiedCount++
    } else {
        Write-Warning "File missing: $srcPath"
    }
}

Write-Host "`n======================================================================" -ForegroundColor Cyan
Write-Host "  AUDITOR PACKAGE COMPLETE: $copiedCount / $($FilesToCollect.Count) FILES BUNDLED" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Cyan
