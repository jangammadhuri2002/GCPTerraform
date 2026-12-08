<#
.SYNOPSIS
    CIS Safeguard 8.6: 1-Click Cloud DNS Query Logging Activator.
.DESCRIPTION
    Creates or updates a Google Cloud DNS Server Policy to enforce DNS query logging
    (--enable-logging) on specified VPC networks. Safe dry-run by default. Pass -Live to apply.
.PARAMETER ProjectId
    The Google Cloud Project ID (DEV/UAT/PROD).
.PARAMETER NetworkName
    The target VPC network (default: "default").
.PARAMETER PolicyName
    Name of the DNS policy (default: "appraiso-dns-logging-policy").
.PARAMETER Live
    Switch parameter. If omitted, runs in safe dry-run mode.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\enable_cloud_dns_logging.ps1 -ProjectId "newaiproject-510015"
    powershell -ExecutionPolicy Bypass -File .\enable_cloud_dns_logging.ps1 -ProjectId "newaiproject-510015" -Live
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ProjectId,

    [Parameter(Mandatory = $false)]
    [string]$NetworkName = "default",

    [Parameter(Mandatory = $false)]
    [string]$PolicyName = "appraiso-dns-logging-policy",

    [Parameter(Mandatory = $false)]
    [switch]$Live
)

$ErrorActionPreference = "Stop"
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS Safeguard 8.6: Cloud DNS Query Logging Provisioner       " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Resolve Project ID
if (-not $ProjectId) {
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
    if (-not $ProjectId) { $ProjectId = "newaiproject-510015" }
}
Write-Host "[+] Target Project: $ProjectId" -ForegroundColor Green
Write-Host "[+] Target VPC Network: $NetworkName" -ForegroundColor Green
Write-Host "[*] Execution Mode: $(if ($Live) { 'LIVE CREATION ACTIVE' } else { 'DRY RUN (Safe Inspection Only)' })" -ForegroundColor Yellow

# 2. Check Existing DNS Policies
Write-Host "`n[*] Inspecting current Cloud DNS server policies in $ProjectId..." -ForegroundColor Yellow
$existingPoliciesJson = gcloud dns policies list --project=$ProjectId --format=json 2>$null
$existingPolicies = @()
if ($existingPoliciesJson) {
    try { $existingPolicies = $existingPoliciesJson | ConvertFrom-Json } catch { $existingPolicies = @() }
}

$matchingPolicy = $existingPolicies | Where-Object { $_.name -eq $PolicyName }

if (-not $Live) {
    Write-Host "`n[DRY RUN] Would execute the following gcloud command:" -ForegroundColor Cyan
    if ($matchingPolicy) {
        Write-Host "gcloud dns policies update $PolicyName --project=$ProjectId --enable-logging --networks=$NetworkName" -ForegroundColor White
    } else {
        Write-Host "gcloud dns policies create $PolicyName --project=$ProjectId --enable-logging --networks=$NetworkName --description='CIS 8.6 DNS Query Audit Logging'" -ForegroundColor White
    }
    Write-Host "`n[i] Run with -Live when you are ready to enable Cloud DNS logging live!" -ForegroundColor Green
    exit 0
}

# 3. Live Execution
if ($matchingPolicy) {
    Write-Host "[*] Policy '$PolicyName' already exists. Updating to ensure --enable-logging is active..." -ForegroundColor Yellow
    gcloud dns policies update $PolicyName --project=$ProjectId --enable-logging --networks=$NetworkName
    Write-Host "[+] Successfully updated Cloud DNS Policy '$PolicyName' with --enable-logging!" -ForegroundColor Green
} else {
    Write-Host "[*] Creating new Cloud DNS Server Policy '$PolicyName' with --enable-logging..." -ForegroundColor Yellow
    gcloud dns policies create $PolicyName --project=$ProjectId --enable-logging --networks=$NetworkName --description="CIS 8.6 DNS Query Audit Logging"
    Write-Host "[+] Successfully created Cloud DNS Policy '$PolicyName' on network '$NetworkName'!" -ForegroundColor Green
}

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   CIS 8.6 Cloud DNS Query Logging Enforced Successfully!        " -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Cyan
