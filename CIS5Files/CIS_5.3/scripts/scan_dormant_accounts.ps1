# ==============================================================================
# CIS 5.3: 1-CLICK DORMANT ACCOUNT SCANNER (PowerShell)
# Enforces the 45-Day Inactivity Disablement Rule
# ==============================================================================

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "       APPRAISO CIS 5.3: 45-DAY DORMANT ACCOUNT SCANNER             " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

$SCRIPTS_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
python "$SCRIPTS_DIR\scan_dormant_accounts.py"

Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host " CIS 5.3 Scan Complete! Check CIS5Files/CIS_5.3 for evidence files." -ForegroundColor Green
Write-Host "====================================================================`n" -ForegroundColor Green
