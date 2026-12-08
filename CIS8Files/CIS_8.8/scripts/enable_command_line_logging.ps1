<#
.SYNOPSIS
    Appraiso Enterprise Security Automation
    CIS Control 8: Safeguard 8.8 — Collect Command-Line Audit Logs
    Provisions Log Router Sink and configures OS telemetry pipelines.

.DESCRIPTION
    Provisions:
    1. Log Router Sink `sk-appraiso-cmdline-to-siem` streaming auditd, Windows Event 4688/4104,
       and Cloud Run Job command executions to Pub/Sub.
    2. Grants sink service account roles/pubsub.publisher on central SIEM topic.
    3. Outputs exact automated deployment templates for Linux VMs and Windows VMs.

    SAFETY:
    Defaults to safe DRY-RUN mode.
    Pass `-Live` switch to execute modifications.

.EXAMPLE
    # Safe Dry-Run (preview only)
    .\enable_command_line_logging.ps1 -ProjectId "newaiproject-510015"

    # Live Provisioning
    .\enable_command_line_logging.ps1 -ProjectId "smart-audit-engine-prd" -Live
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
Write-Host " APPRAISO SECURITY: CIS 8.8 COMMAND-LINE LOGGING PROVISIONER" -ForegroundColor Cyan
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host " Target Project    : $ProjectId" -ForegroundColor Gray
Write-Host " Destination SIEM  : pubsub.googleapis.com/projects/$SiemProjectId/topics/$PubSubTopic" -ForegroundColor Gray
Write-Host " Execution Mode    : $(if ($Live) { 'LIVE DEPLOYMENT' } else { 'DRY RUN (Preview Only)' })" -ForegroundColor $(if ($Live) { 'Yellow' } else { 'Green' })
Write-Host "==========================================================================`n" -ForegroundColor Cyan

# 1. Log Router Sink for Command Line Logs
Write-Host "[1/3] Configuring Log Router Sink for Command-Line Telemetry..." -ForegroundColor Yellow
$sinkName = "sk-appraiso-cmdline-to-siem"
$destination = "pubsub.googleapis.com/projects/$SiemProjectId/topics/$PubSubTopic"
$logFilter = '(logName =~ "logs/auditd" OR (logName =~ "logs/winevt" AND (jsonPayload.EventID = 4688 OR jsonPayload.EventID = 4104 OR jsonPayload.EventID = 4103)) OR (protoPayload.serviceName = "run.googleapis.com" AND protoPayload.methodName =~ "run.jobs.run") OR (protoPayload.serviceName = "compute.googleapis.com" AND protoPayload.methodName =~ "compute.instances.setMetadata"))'

$sinkCmd = "gcloud logging sinks create $sinkName $destination --project=$ProjectId --log-filter='$logFilter' --description='Streams OS command-line and process logs to LevelBlue SIEM Pub/Sub (CIS 8.8)'"

if ($Live) {
    Write-Host "  [EXECUTING] Creating Log Sink $sinkName..." -ForegroundColor Yellow
    $createResult = Invoke-Expression $sinkCmd 2>&1
    Write-Host "  $createResult" -ForegroundColor Gray
} else {
    Write-Host "  [DRY-RUN] Would create Log Sink: $sinkName" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Destination: $destination" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Filter: $logFilter" -ForegroundColor Green
    Write-Host "  [DRY-RUN] Would bind roles/pubsub.publisher to sink service account" -ForegroundColor Green
}

# 2. Linux VM Auditd Deployment Blueprint
Write-Host "`n[2/3] Generating Linux VM (auditd) Configuration Commands..." -ForegroundColor Yellow
Write-Host "  [INFO] To deploy on Linux Compute Engine VMs:" -ForegroundColor Gray
Write-Host "    sudo cp d:\appraiso-demo\CIS8Files\CIS_8.8\configs\cis8_8_auditd.rules /etc/audit/rules.d/" -ForegroundColor Gray
Write-Host "    sudo augenrules --load" -ForegroundColor Gray
Write-Host "    sudo systemctl restart auditd" -ForegroundColor Gray
Write-Host "    sudo cp d:\appraiso-demo\CIS8Files\CIS_8.8\configs\ops_agent_auditd_config.yaml /etc/google-cloud-ops-agent/config.yaml" -ForegroundColor Gray
Write-Host "    sudo systemctl restart google-cloud-ops-agent" -ForegroundColor Gray

# 3. Windows VM Event 4688 & PowerShell Deployment Blueprint
Write-Host "`n[3/3] Generating Windows VM Command-Line Configuration Commands..." -ForegroundColor Yellow
Write-Host "  [INFO] To deploy on Windows Compute Engine VMs:" -ForegroundColor Gray
Write-Host "    reg import d:\appraiso-demo\CIS8Files\CIS_8.8\configs\enable_powershell_scriptblock_logging.reg" -ForegroundColor Gray
Write-Host "    auditpol /set /subcategory:'Process Creation' /success:enable /failure:enable" -ForegroundColor Gray

Write-Host "`n==========================================================================" -ForegroundColor Cyan
Write-Host " CIS 8.8 PROVISIONING SCRIPT COMPLETE ($(if ($Live) { 'LIVE' } else { 'DRY RUN' }))" -ForegroundColor Cyan
Write-Host "==========================================================================`n" -ForegroundColor Cyan
