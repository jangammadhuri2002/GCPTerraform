# ==============================================================================
# CIS 5.4: 1-CLICK ADMINISTRATIVE PRIVILEGE AUDITOR (PowerShell)
# Verifies Least-Privilege IAM & Prohibits Primitive Owner/Editor Roles
# ==============================================================================

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "    APPRAISO CIS 5.4: ADMINISTRATIVE PRIVILEGE AUDITOR            " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

$SCRIPTS_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
python "$SCRIPTS_DIR\audit_admin_privileges.py"

Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host " CIS 5.4 Audit Complete! Check CIS5Files/CIS_5.4 for evidence files." -ForegroundColor Green
Write-Host "====================================================================`n" -ForegroundColor Green
