# ==============================================================================
# CIS 5.5: 1-CLICK SERVICE ACCOUNT INVENTORY & AUDITOR (PowerShell)
# Multi-Project Capable: Audits current project or any newly assigned project!
# ==============================================================================

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectId = ""
)

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "    APPRAISO CIS 5.5: SERVICE ACCOUNT INVENTORY & KEY AUDITOR      " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

# Auto-detect active gcloud project if not explicitly supplied
if (-not $ProjectId) {
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
}

if ($ProjectId -and $ProjectId -ne "(unset)") {
    Write-Host "[*] Detected Target GCP Project: $ProjectId" -ForegroundColor Green
} else {
    Write-Host "[!] No active gcloud project detected. Defaulting to demonstration baseline." -ForegroundColor Yellow
    $ProjectId = "newaiproject-510015"
}

$SCRIPTS_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path

if ($ProjectId) {
    python "$SCRIPTS_DIR\collect_and_audit_service_accounts.py" --project $ProjectId
} else {
    python "$SCRIPTS_DIR\collect_and_audit_service_accounts.py"
}

Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host " CIS 5.5 Audit Complete! Check CIS5Files/CIS_5.5 for evidence files." -ForegroundColor Green
Write-Host "====================================================================`n" -ForegroundColor Green
