<#
.SYNOPSIS
    CIS Safeguard 8.5: 1-Click GCP Log Router Sink Creator to SIEM Pub/Sub.
.DESCRIPTION
    Creates the dedicated Log Router Sink in your GCP project to capture
    Cloud Run Jobs, Cloud Run Services, Cloud Storage, SQL, and IAM logs,
    routing them directly to the SIEM Pub/Sub topic with all 7 mandatory attributes.
.PARAMETER ProjectId
    The Google Cloud Project ID (DEV/UAT/PROD).
.PARAMETER SiemTopic
    The full Pub/Sub topic URI (e.g. pubsub.googleapis.com/projects/msxi-secops/topics/levelblue-logs).
.PARAMETER DryRun
    If true, inspects command without creating the sink.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\create_detailed_audit_sink_to_siem.ps1 -ProjectId "newaiproject-510015" -DryRun $true
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ProjectId,

    [Parameter(Mandatory = $false)]
    [string]$SiemTopic = "pubsub.googleapis.com/projects/newaiproject-510015/topics/appraiso-siem-audit-logs",

    [Parameter(Mandatory = $false)]
    [switch]$Live
)

$ErrorActionPreference = "Stop"
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS 8.5: Log Router Sink to SIEM Creator (Cloud Run + Audit)  " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Resolve Project ID
if (-not $ProjectId) {
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
    if (-not $ProjectId) { $ProjectId = "newaiproject-510015" }
}
Write-Host "[+] Target Workload Project: $ProjectId" -ForegroundColor Green
Write-Host "[+] SIEM Destination Topic: $SiemTopic" -ForegroundColor Green
Write-Host "[*] Execution Mode: $(if ($Live) { 'LIVE CREATION ACTIVE' } else { 'DRY RUN (Safe Inspection Only)' })" -ForegroundColor Yellow

$sinkName = "appraiso-detailed-audit-to-siem-sink"
$logFilter = 'logName:"/logs/cloudaudit.googleapis.com%2Factivity" OR (logName:"/logs/cloudaudit.googleapis.com%2Fdata_access" AND (protoPayload.serviceName="storage.googleapis.com" OR protoPayload.serviceName="sqladmin.googleapis.com" OR protoPayload.serviceName="secretmanager.googleapis.com" OR protoPayload.serviceName="iam.googleapis.com" OR protoPayload.serviceName="run.googleapis.com")) OR resource.type="cloud_run_job" OR resource.type="cloud_run_revision"'

Write-Host "`n[*] Configuring Log Router Filter to capture the 7 mandatory attributes:" -ForegroundColor Yellow
Write-Host "    - Cloud Run Jobs (resource.type=cloud_run_job)" -ForegroundColor White
Write-Host "    - Cloud Run Services (resource.type=cloud_run_revision)" -ForegroundColor White
Write-Host "    - Cloud Storage, SQL, Secrets & IAM Data Access" -ForegroundColor White
Write-Host "    - Admin Activity & Policy Changes" -ForegroundColor White

if (-not $Live) {
    Write-Host "`n[DRY RUN] Would execute the following gcloud command:" -ForegroundColor Cyan
    Write-Host "gcloud logging sinks create $sinkName $SiemTopic --project=$ProjectId --log-filter='$logFilter'" -ForegroundColor White
    Write-Host "`n[i] Run with -Live when you are ready to create the sink live!" -ForegroundColor Green
    exit 0
}

Write-Host "`n[*] Creating Log Router Sink: $sinkName..." -ForegroundColor Yellow
try {
    $createOutput = gcloud logging sinks create $sinkName $SiemTopic --project=$ProjectId --log-filter=$logFilter --format=json 2>$null
    Write-Host "[+] Log Router Sink created successfully!" -ForegroundColor Green
    
    # Extract the sink's dedicated writer identity
    $sinkDetails = gcloud logging sinks describe $sinkName --project=$ProjectId --format=json | ConvertFrom-Json
    $writerIdentity = $sinkDetails.writerIdentity
    Write-Host "[+] Dedicated Sink Writer Service Account: $writerIdentity" -ForegroundColor Green
    Write-Host "[!] Action Required: Grant 'roles/pubsub.publisher' to $writerIdentity on the SIEM topic." -ForegroundColor Yellow
} catch {
    Write-Host "[!] Error or Sink already exists. Updating existing sink filter..." -ForegroundColor Yellow
    gcloud logging sinks update $sinkName $SiemTopic --project=$ProjectId --log-filter=$logFilter
    Write-Host "[+] Log Router Sink updated successfully!" -ForegroundColor Green
}

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS 8.5 Log Router Sink to SIEM Configuration Complete!       " -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Cyan
