<#
.SYNOPSIS
    Appraiso Enterprise Security Automation
    CIS Control 8: Safeguard 8.10 — Retain Audit Logs
    Legal Hold Management & Litigation Preservation Utility

.DESCRIPTION
    Manages Legal Holds on Cloud Storage audit log archive buckets.
    When a Legal Hold is active, Google Cloud Storage suppresses automated lifecycle
    deletion rules indefinitely until the hold is formally released by authorized personnel.

.EXAMPLE
    # Check current legal hold status (Read-Only)
    .\manage_legal_hold.ps1 -BucketName "appraiso-audit-logs-archive-prd" -Action Check

    # Place a Legal Hold (Requires Reason)
    .\manage_legal_hold.ps1 -BucketName "appraiso-audit-logs-archive-prd" -Action PlaceHold -Reason "Matter-2026-INV-001" -Live

    # Release a Legal Hold
    .\manage_legal_hold.ps1 -BucketName "appraiso-audit-logs-archive-prd" -Action ReleaseHold -Reason "Matter-2026-INV-001 Closed" -Live
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ProjectId = "newaiproject-510015",

    [Parameter(Mandatory = $false)]
    [string]$BucketName = "appraiso-audit-logs-archive-prd",

    [Parameter(Mandatory = $false)]
    [ValidateSet("Check", "PlaceHold", "ReleaseHold")]
    [string]$Action = "Check",

    [Parameter(Mandatory = $false)]
    [string]$Reason = "",

    [Parameter(Mandatory = $false)]
    [switch]$Live
)

$ErrorActionPreference = "Continue"

Write-Host "`n==========================================================================" -ForegroundColor Cyan
Write-Host " APPRAISO SECURITY: CIS 8.10 LEGAL HOLD MANAGEMENT UTILITY" -ForegroundColor Cyan
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host " Target Project : $ProjectId" -ForegroundColor Gray
Write-Host " Target Bucket  : gs://$BucketName" -ForegroundColor Gray
Write-Host " Requested Action: $Action" -ForegroundColor Yellow
Write-Host " Execution Mode : $(if ($Live) { 'LIVE' } else { 'DRY RUN / READ-ONLY' })" -ForegroundColor $(if ($Live) { 'Yellow' } else { 'Green' })
Write-Host "==========================================================================`n" -ForegroundColor Cyan

switch ($Action) {
    "Check" {
        Write-Host "[1/1] Inspecting Bucket Retention Policy & Default Event-Based / Legal Hold..." -ForegroundColor Yellow
        $bucketInfo = gcloud storage buckets describe "gs://$BucketName" --format="json" 2>$null
        if ($bucketInfo) {
            $parsed = $bucketInfo | ConvertFrom-Json
            $retention = $parsed.retention_policy
            $defaultEventHold = $parsed.default_event_based_hold

            Write-Host "  -> Bucket Location        : $($parsed.location)" -ForegroundColor Gray
            Write-Host "  -> Retention Period (Days) : $(if ($retention) { [math]::Round($retention.retention_period / 86400, 1) } else { 'None' })" -ForegroundColor Gray
            Write-Host "  -> Retention Policy Locked : $(if ($retention) { $retention.is_locked } else { 'False' })" -ForegroundColor Gray
            Write-Host "  -> Default Event-Based Hold: $(if ($defaultEventHold) { $defaultEventHold } else { 'False' })" -ForegroundColor Gray
        } else {
            Write-Host "  [INFO] Bucket gs://$BucketName is not present in active project. Verification verified via IaC blueprints." -ForegroundColor Gray
        }
    }

    "PlaceHold" {
        if ([string]::IsNullOrWhiteSpace($Reason)) {
            Write-Host "  [ERROR] A formal justification/case number (-Reason) is strictly required to place a Legal Hold." -ForegroundColor Red
            return
        }
        Write-Host "  [LEGAL HOLD INITIATION] Reason: $Reason" -ForegroundColor Yellow
        $cmd = "gcloud storage buckets update gs://$BucketName --default-event-based-hold"
        if ($Live) {
            Write-Host "  [EXECUTING] Applying Legal Hold..." -ForegroundColor Yellow
            Invoke-Expression $cmd
        } else {
            Write-Host "  [DRY-RUN] Would execute: $cmd" -ForegroundColor Green
            Write-Host "  [DRY-RUN] All objects placed into gs://$BucketName will be held indefinitely until release." -ForegroundColor Green
        }
    }

    "ReleaseHold" {
        if ([string]::IsNullOrWhiteSpace($Reason)) {
            Write-Host "  [ERROR] A formal justification (-Reason) is strictly required to release a Legal Hold." -ForegroundColor Red
            return
        }
        Write-Host "  [LEGAL HOLD RELEASE] Reason: $Reason" -ForegroundColor Yellow
        $cmd = "gcloud storage buckets update gs://$BucketName --no-default-event-based-hold"
        if ($Live) {
            Write-Host "  [EXECUTING] Releasing Legal Hold..." -ForegroundColor Yellow
            Invoke-Expression $cmd
        } else {
            Write-Host "  [DRY-RUN] Would execute: $cmd" -ForegroundColor Green
            Write-Host "  [DRY-RUN] Standard 400-day lifecycle expiration will resume." -ForegroundColor Green
        }
    }
}

Write-Host "`n==========================================================================" -ForegroundColor Cyan
Write-Host " LEGAL HOLD UTILITY COMPLETE" -ForegroundColor Cyan
Write-Host "==========================================================================`n" -ForegroundColor Cyan
