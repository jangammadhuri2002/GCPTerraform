<#
.SYNOPSIS
    CIS Safeguard 8.4: Apply Chrony Dual-NTP & UTC to Google Compute Engine VMs.
.DESCRIPTION
    Applies the CIS 8.4 time synchronization configuration (Google Internal NTP + Google Anycast
    + UTC Timezone) to target Compute Engine VMs (e.g. Qdrant Vector DB, LevelBlue Sensor).
.PARAMETER ProjectId
    The Google Cloud Project ID (DEV/UAT/PROD).
.PARAMETER InstanceName
    The name of the GCE Instance (e.g., qdrant-dev-vm).
.PARAMETER Zone
    The GCP Zone (e.g., us-central1-a).
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\apply_vm_time_sync_gcloud.ps1 -ProjectId "newaiproject-510015" -InstanceName "qdrant-dev-vm" -Zone "us-central1-a"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ProjectId,

    [Parameter(Mandatory = $false)]
    [string]$InstanceName,

    [Parameter(Mandatory = $false)]
    [string]$Zone
)

$ErrorActionPreference = "Stop"
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS Safeguard 8.4: GCE VM Time Synchronization Provisioner   " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Resolve Project ID
if (-not $ProjectId) {
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
    if (-not $ProjectId) { $ProjectId = "newaiproject-510015" }
}
Write-Host "[+] Target Project: $ProjectId" -ForegroundColor Green

# 2. Check for instances if not provided
if (-not $InstanceName) {
    Write-Host "[*] Discovering Compute Engine instances in project $ProjectId..." -ForegroundColor Yellow
    $instancesRaw = gcloud compute instances list --project=$ProjectId --format="csv[no-heading](name,zone,status)" 2>$null
    if (-not $instancesRaw) {
        Write-Host "[!] No active Compute Engine instances found in project '$ProjectId'." -ForegroundColor Yellow
        Write-Host "[i] When you deploy a VM (like Qdrant or LevelBlue Sensor), you can run this script with -InstanceName <name> -Zone <zone>." -ForegroundColor Cyan
        exit 0
    }
    Write-Host "[+] Found instances:" -ForegroundColor Green
    $instancesRaw | ForEach-Object { Write-Host "    - $_" -ForegroundColor White }
    Write-Host "[i] To apply to a specific instance, specify -InstanceName <name> -Zone <zone>" -ForegroundColor Cyan
    exit 0
}

# 3. Path to the configuration bash script
$scriptPath = Join-Path $PSScriptRoot "configure_linux_ntp_chrony.sh"
if (-not (Test-Path $scriptPath)) {
    Write-Error "Could not locate configure_linux_ntp_chrony.sh at $scriptPath"
}

Write-Host "[*] Uploading & executing CIS 8.4 Chrony configurator on VM: $InstanceName ($Zone)..." -ForegroundColor Yellow

# Use gcloud compute ssh to run the script remotely
$zoneParam = if ($Zone) { "--zone=$Zone" } else { "" }
gcloud compute scp $scriptPath "${InstanceName}:/tmp/configure_linux_ntp_chrony.sh" --project=$ProjectId $zoneParam
gcloud compute ssh $InstanceName --project=$ProjectId $zoneParam --command="chmod +x /tmp/configure_linux_ntp_chrony.sh && sudo /tmp/configure_linux_ntp_chrony.sh"

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS 8.4 Time Sync Applied & Verified on $InstanceName!        " -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Cyan
