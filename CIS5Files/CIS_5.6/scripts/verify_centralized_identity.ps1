# ==============================================================================
# CIS 5.6: 1-CLICK CENTRALIZED ACCOUNT MANAGEMENT AUDITOR (PowerShell)
# Verifies Dual-Directory Centralization (Flow 1: Entra ID + Flow 2: Firebase/Cloud Identity)
# ==============================================================================

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "    APPRAISO CIS 5.6: CENTRALIZED ACCOUNT MANAGEMENT AUDITOR       " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

$SCRIPTS_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
python "$SCRIPTS_DIR\verify_centralized_identity.py"

Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host " CIS 5.6 Audit Complete! Check CIS5Files/CIS_5.6 for evidence files." -ForegroundColor Green
Write-Host "====================================================================`n" -ForegroundColor Green
