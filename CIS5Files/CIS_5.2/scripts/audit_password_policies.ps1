# ==============================================================================
# CIS 5.2: 1-CLICK PASSWORD POLICY COMPLIANCE AUDITOR (PowerShell)
# ==============================================================================

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "       APPRAISO CIS 5.2: PASSWORD POLICY COMPLIANCE AUDITOR         " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

$SCRIPTS_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
python "$SCRIPTS_DIR\audit_password_policies.py"

Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host " CIS 5.2 Audit Complete! Check CIS5Files/CIS_5.2 for evidence files." -ForegroundColor Green
Write-Host "====================================================================`n" -ForegroundColor Green
