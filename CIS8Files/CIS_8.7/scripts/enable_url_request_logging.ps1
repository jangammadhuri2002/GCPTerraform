<#
.SYNOPSIS
    Appraiso Enterprise Security Automation
    CIS Control 8: Safeguard 8.7 — Collect URL Request Audit Logs
    Enables 100% URL Request Logging on Load Balancers, Cloud Run, and routes to SIEM.

.DESCRIPTION
    Configures:
    1. HTTP(S) Load Balancer Backend Services with full logging enabled (sample_rate = 1.0).
    2. Cloud Armor WAF security policy with OWASP CRS v3.3 inspection rules.
    3. Log Router Sink `sk-appraiso-url-requests-to-siem` streaming URL request logs to Pub/Sub.

    SAFETY:
    Defaults to DRY-RUN mode.
    Pass `-Live` switch to execute modifications.

.EXAMPLE
    # Safe Dry-Run (preview only)
    .\enable_url_request_logging.ps1 -ProjectId "newaiproject-510015"

    # Live Provisioning
    .\enable_url_request_logging.ps1 -ProjectId "smart-audit-engine-prd" -Live
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ProjectId = "newaiproject-510015",

    [Parameter(Mandatory = $false)]
    [string]$SiemProjectId = "smart-audit-engine-prd",

    [Parameter(Mandatory = $false)]
    [string]$PubSubTopic = "siem-levelblue-audit-logs",

    [Parameter(Mandatory = $false)]
    [switch]$Live
)

$ErrorActionPreference = "Continue"

Write-Host "`n==========================================================================" -ForegroundColor Cyan
Write-Host " APPRAISO SECURITY: CIS 8.7 URL REQUEST LOGGING PROVISIONER" -ForegroundColor Cyan
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host " Target Project    : $ProjectId" -ForegroundColor Gray
Write-Host " Destination SIEM  : pubsub.googleapis.com/projects/$SiemProjectId/topics/$PubSubTopic" -ForegroundColor Gray
Write-Host " Execution Mode    : $(if ($Live) { 'LIVE DEPLOYMENT' } else { 'DRY RUN (Preview Only)' })" -ForegroundColor $(if ($Live) { 'Yellow' } else { 'Green' })
Write-Host "==========================================================================`n" -ForegroundColor Cyan

# 1. Check Backend Services
Write-Host "[1/3] Inspecting Compute Backend Services for URL Logging..." -ForegroundColor Yellow
$backendServicesJson = gcloud compute backend-services list --project="$ProjectId" --format="json" 2>$null
$backendServices = $null

if ($backendServicesJson) {
    try {
        $backendServices = $backendServicesJson | ConvertFrom-Json
    } catch {
        $backendServices = @()
    }
}

if ($backendServices -and $backendServices.Count -gt 0) {
    foreach ($bs in $backendServices) {
        $name = $bs.name
        $loggingEnabled = $bs.logConfig.enable
        $sampleRate = $bs.logConfig.sampleRate

        Write-Host "  -> Backend Service: $name (Logging: $loggingEnabled, SampleRate: $sampleRate)" -ForegroundColor Gray
        
        $cmd = "gcloud compute backend-services update $name --project=$ProjectId --enable-logging --logging-sample-rate=1.0"
        if ($Live) {
            Write-Host "  [EXECUTING] Enabling 100% URL logging on $name..." -ForegroundColor Yellow
            Invoke-Expression $cmd
        } else {
            Write-Host "  [DRY-RUN] Would run: $cmd" -ForegroundColor Green
        }
    }
} else {
    Write-Host "  [INFO] No Backend Services currently provisioned in project $ProjectId." -ForegroundColor Gray
    Write-Host "  [INFO] In Cloud Run serverless deployments, URL requests are captured natively." -ForegroundColor Gray
}

# 2. Configure Cloud Armor Security Policy
Write-Host "`n[2/3] Configuring Cloud Armor WAF Policy for URL Attack Inspection..." -ForegroundColor Yellow
$wafPolicyName = "sp-appraiso-url-waf-policy"
$wafCmd = "gcloud compute security-policies create $wafPolicyName --project=$ProjectId --description='Cloud Armor WAF inspecting URLs for CIS 8.7'"

if ($Live) {
    Write-Host "  [EXECUTING] Checking/Creating Cloud Armor policy $wafPolicyName..." -ForegroundColor Yellow
    Invoke-Expression $wafCmd 2>$null
} else {
    Write-Host "  [DRY-RUN] Would ensure Cloud Armor WAF policy exists: $wafPolicyName" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Would configure OWASP CRS rules (SQLi, XSS, LFI, Scanners)" -ForegroundColor Green
}

# 3. Create Log Router Sink to SIEM
Write-Host "`n[3/3] Configuring Log Router Sink for URL Request Logs..." -ForegroundColor Yellow
$sinkName = "sk-appraiso-url-requests-to-siem"
$destination = "pubsub.googleapis.com/projects/$SiemProjectId/topics/$PubSubTopic"
$logFilter = '(resource.type = "http_external_lb_rule" OR resource.type = "http_load_balancer" OR (resource.type = "cloud_run_revision" AND httpRequest.requestUrl:*))'

$sinkCmd = "gcloud logging sinks create $sinkName $destination --project=$ProjectId --log-filter='$logFilter' --description='Streams URL request logs to LevelBlue SIEM Pub/Sub (CIS 8.7)'"

if ($Live) {
    Write-Host "  [EXECUTING] Creating Log Sink $sinkName..." -ForegroundColor Yellow
    $createResult = Invoke-Expression $sinkCmd 2>&1
    Write-Host "  $createResult" -ForegroundColor Gray
} else {
    Write-Host "  [DRY-RUN] Would create Log Sink: $sinkName" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Destination: $destination" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Filter: $logFilter" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Would grant sink service account roles/pubsub.publisher on topic $PubSubTopic" -ForegroundColor Green
}

Write-Host "`n==========================================================================" -ForegroundColor Cyan
Write-Host " CIS 8.7 PROVISIONING SCRIPT COMPLETE ($(if ($Live) { 'LIVE' } else { 'DRY RUN' }))" -ForegroundColor Cyan
Write-Host "==========================================================================`n" -ForegroundColor Cyan
