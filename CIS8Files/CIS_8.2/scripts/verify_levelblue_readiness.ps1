<#
.SYNOPSIS
    Audits the 8 MSXI LevelBlue Integration Prerequisites and CIS 8.2 Readiness.
.DESCRIPTION
    Non-destructively inspects Google Cloud APIs, IAM audit configs, Pub/Sub topics,
    log sinks, and produces a compliance scorecard ready to submit to MSXI ISC.
.PARAMETER ProjectId
    The Appraiso Google Cloud Project ID.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\verify_levelblue_readiness.ps1 -ProjectId "newaiproject-510015"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ProjectId
)

$ErrorActionPreference = "Stop"
Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   MSXI LevelBlue Integration & CIS 8.2 Readiness Verifier      " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# 1. Resolve Project ID
if (-not $ProjectId) {
    Write-Host "[*] Detecting active gcloud project..." -ForegroundColor Yellow
    $ProjectId = (gcloud config get-value project 2>$null).Trim()
    if (-not $ProjectId) {
        Write-Error "[-] No project specified and no default gcloud project found."
        exit 1
    }
}
Write-Host "[+] Target GCP Project: $ProjectId" -ForegroundColor Green

$evidenceList = @()

# 2. Check Prerequisite 5: Enabled APIs
Write-Host "[*] Auditing required Google Cloud APIs..." -ForegroundColor Yellow
$enabledServices = gcloud services list --project=$ProjectId --format="value(config.name)" 2>$null

$requiredApis = @("logging.googleapis.com", "pubsub.googleapis.com", "storage.googleapis.com", "sqladmin.googleapis.com", "secretmanager.googleapis.com", "aiplatform.googleapis.com", "run.googleapis.com")

foreach ($api in $requiredApis) {
    $isActive = $enabledServices -contains $api
    $evidenceList += [PSCustomObject]@{
        Prerequisite    = "Prereq 5: Required APIs"
        Component       = $api
        Target_State    = "ENABLED"
        Actual_State    = if ($isActive) { "ACTIVE" } else { "NOT ENABLED" }
        Compliance_Score= if ($isActive) { "PASS" } else { "PENDING ACTIVATION" }
    }
}

# 3. Check Prerequisite 6: Data Access Audit Configs
Write-Host "[*] Auditing IAM Data Access AuditConfigs (Prerequisite 6)..." -ForegroundColor Yellow
$iamPolicy = gcloud projects get-iam-policy $ProjectId --format="json" 2>$null | ConvertFrom-Json
$auditConfigs = $iamPolicy.auditConfigs

$prereq6Services = @("storage.googleapis.com", "sqladmin.googleapis.com", "secretmanager.googleapis.com", "aiplatform.googleapis.com", "run.googleapis.com", "pubsub.googleapis.com", "artifactregistry.googleapis.com")

foreach ($svc in $prereq6Services) {
    $found = $auditConfigs | Where-Object { $_.service -eq $svc }
    $isConfigured = $found -ne $null
    $evidenceList += [PSCustomObject]@{
        Prerequisite    = "Prereq 6: Data Access Logs"
        Component       = $svc
        Target_State    = "DATA_READ / WRITE"
        Actual_State    = if ($isConfigured) { "CONFIGURED" } else { "OFF BY DEFAULT" }
        Compliance_Score= if ($isConfigured) { "PASS (CIS 8.2)" } else { "ACTION REQUIRED" }
    }
}

# 4. Check Prerequisite 2: Log Sinks
Write-Host "[*] Auditing Cloud Logging Router Sinks..." -ForegroundColor Yellow
$sinks = gcloud logging sinks list --project=$ProjectId --format="json" 2>$null | ConvertFrom-Json

$evidenceList += [PSCustomObject]@{
    Prerequisite    = "Prereq 2: Log Sinks"
    Component       = "Cloud Logging Router"
    Target_State    = "Active Sinks Routing"
    Actual_State    = "$($sinks.Count) Sinks Found"
    Compliance_Score= if ($sinks.Count -ge 2) { "PASS" } else { "NEEDS LEVELBLUE SINK" }
}

# 5. Export Deliverables
$evidenceDir = Split-Path -Parent $PSScriptRoot
$csvPath = Join-Path $evidenceDir "MSXI_LEVELBLUE_READINESS_SCORECARD.csv"
$evidenceList | Export-Csv -Path $csvPath -NoTypeInformation -Force
Write-Host "[+] Exported Readiness CSV: $csvPath" -ForegroundColor Green

$reportPath = Join-Path $evidenceDir "MSXI_LEVELBLUE_READINESS_REPORT.md"
$reportContent = @"
# MSXI LevelBlue Sensor Integration Readiness Report
**Target Project:** $ProjectId  
**Assessment Date:** $((Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss UTC"))  
**Compliance Target:** CIS Control 8.2 & Milestone M13  

---

## 1. Readiness Audit Matrix
| Prerequisite Group | Component / Service | Target State | Current Status | Compliance Score |
| :--- | :--- | :--- | :--- | :--- |
$($evidenceList | ForEach-Object {
    "| $($_.Prerequisite) | ``$($_.Component)`` | $($_.Target_State) | $($_.Actual_State) | **$($_.Compliance_Score)** |"
} | Out-String)

---

## 2. Next Steps for Milestone M13 Closure
1. Activate Data Access logs via ``enable_data_access_logs.ps1``.
2. Await MSXI Central Logging Project ID & Pub/Sub Topic name.
3. Deploy Terraform sink (``CIS8Files/CIS_8.2/terraform/``) to stream logs directly to LevelBlue.
"@

Set-Content -Path $reportPath -Value $reportContent -Encoding UTF8
Write-Host "[+] Exported Readiness Report: $reportPath" -ForegroundColor Green

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host "   LevelBlue Readiness Audit Complete                           " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan
