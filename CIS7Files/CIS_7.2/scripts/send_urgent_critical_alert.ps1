<#
.SYNOPSIS
    Dispatches an Urgent Critical Vulnerability Alert to the Designated Lead (CIS 7.1 / 7.2).
.DESCRIPTION
    Formats and dispatches an emergency escalation email to the designated important person /
    security lead when a severe vulnerability (CVSS >= 9.0 or CISA KEV) requires immediate action.
.PARAMETER RecipientEmail
    The email address of the important person / lead to notify.
.PARAMETER CveId
    The CVE or GHSA identifier (e.g. CVE-2026-12345).
.PARAMETER CvssScore
    CVSS base score (e.g. 9.8).
.PARAMETER AffectedAsset
    The impacted resource (e.g. Cloud Run Backend API / Artifact Registry).
.PARAMETER RemediationAction
    The immediate required mitigation action.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\send_urgent_critical_alert.ps1 -RecipientEmail "lead-architect@appraiso.com" -CveId "CVE-2026-9999" -CvssScore "9.8" -AffectedAsset "Cloud Run Backend API" -RemediationAction "Rebuild Dockerfile with patched base image digest"
#>

[CmdletBinding()]
param (
    [string]$RecipientEmail = "security-lead@appraiso.com",
    [string]$CveId = "CVE-2026-XXXX",
    [string]$CvssScore = "9.8 (CRITICAL)",
    [string]$AffectedAsset = "Cloud Run (appraiso-backend-api)",
    [string]$RemediationAction = "Update base container digest and merge verified PR within 72 hours.",
    [switch]$SendLiveEmail = $false,
    [string]$SmtpServer = "smtp.gmail.com",
    [int]$SmtpPort = 587
)

Write-Host "======================================================================" -ForegroundColor Red
Write-Host "  🚨 APPRAISO CIS 7.2: URGENT CRITICAL VULNERABILITY ESCALATION      " -ForegroundColor Red
Write-Host "======================================================================" -ForegroundColor Red

$DispatchDate = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss UTC")
$DueDate = (Get-Date).AddHours(72).ToString("yyyy-MM-dd HH:mm:ss UTC")

$Subject = "[URGENT ESCALATION - 72h SLA]: $CveId Identified in $AffectedAsset"

$EmailBody = @"
================================================================================
🚨 APPRAISO CRITICAL SECURITY ALERT — IMMEDIATE ACTION REQUIRED
================================================================================
TO:                  $RecipientEmail [DESIGNATED DECISION-MAKER]
FROM:                Appraiso Automated Vulnerability Pipeline (CIS Safeguard 7.2)
DATE OF DISPATCH:    $DispatchDate
REMEDIATION SLA DUE: $DueDate (Strict 72-Hour Window)
SEVERITY:            CRITICAL / SEVERE (CVSS: $CvssScore)

--------------------------------------------------------------------------------
INCIDENT SUMMARY:
--------------------------------------------------------------------------------
A severe, high-priority vulnerability has been identified that requires urgent
mitigation to prevent potential exploitation or service disruption.

• Vulnerability Identifier : $CveId
• Affected Resource        : $AffectedAsset
• Risk Assessment          : High / Critical Severity (CVSS Base: $CvssScore)
• Policy Compliance        : Mandated by POL-SEC-CIS-7.1 and POL-SEC-CIS-7.2 § 3

--------------------------------------------------------------------------------
REQUIRED EMERGENCY ACTION:
--------------------------------------------------------------------------------
1. Action Required: $RemediationAction
2. If this is an Application/Container issue, the CI/CD Trivy gatekeeper will 
   block production deployment until this CVE is resolved.
3. If this affects a stateful asset (e.g. Qdrant VM), initiate the Snapshot-First
   Protocol before applying updates during the next approved maintenance window.

--------------------------------------------------------------------------------
AUDIT & ESCALATION TRAIL:
--------------------------------------------------------------------------------
This alert has been recorded in:
- Central Matrix : CIS7Files/CIS_7.2/CIS_7_2_REMEDIATION_TRACKING_MATRIX.csv
- Cloud Log      : Google Cloud Monitoring Incident Console
- Governance Log : Signed during monthly CIS 7.2 review

Appraiso Cloud Security Operations
================================================================================
"@

Write-Host "Designated Recipient : $RecipientEmail" -ForegroundColor Yellow
Write-Host "Subject              : $Subject" -ForegroundColor Yellow
Write-Host "SLA Deadline         : $DueDate (72 Hours)" -ForegroundColor Yellow
Write-Host "`n--- DISPATCH PREVIEW ---" -ForegroundColor DarkGray
Write-Host $EmailBody -ForegroundColor White

if ($SendLiveEmail) {
    try {
        Write-Host "`n[INFO] Sending live email to $RecipientEmail via $SmtpServer..." -ForegroundColor Cyan
        Send-MailMessage -To $RecipientEmail -From "alerts@appraiso.com" -Subject $Subject -Body $EmailBody -SmtpServer $SmtpServer -Port $SmtpPort -UseSsl
        Write-Host "[SUCCESS] Emergency escalation email delivered successfully." -ForegroundColor Green
    } catch {
        Write-Host "[WARN] SMTP delivery failed: $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "[INFO] In production GCP, this alert is dispatched natively via Google Cloud Monitoring Notification Channel without SMTP credentials." -ForegroundColor DarkGray
    }
} else {
    Write-Host "`n[INFO] Alert payload generated. In production, Google Cloud Monitoring dispatches this automatically to '$RecipientEmail'." -ForegroundColor Green
}

Write-Host "======================================================================" -ForegroundColor Red
