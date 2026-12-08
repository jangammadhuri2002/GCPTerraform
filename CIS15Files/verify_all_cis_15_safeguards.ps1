# ==============================================================================
# Script: verify_all_cis_15_safeguards.ps1
# Description: Master Verification Suite for Appraiso CIS Critical Security Control 15
#              Executes baseline tests for CIS 15.1 through 15.7 sequentially,
#              evaluates all 51 audit controls, and generates a consolidated scorecard.
# Standard: CIS Critical Security Controls v8 / v8.1 - Control 15 (Service Provider Management)
# Compatible: Windows PowerShell 5.1+ / PowerShell Core 7+
# ==============================================================================

[CmdletBinding()]
param(
    [switch]$Detailed = $false
)

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$rootDir = (Resolve-Path "$scriptDir\..").Path

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "   APPRAISO CIS CONTROL 15: MASTER AUDIT VERIFICATION SUITE           " -ForegroundColor Cyan
Write-Host "   Target Standard: CIS Critical Security Controls (v8 / v8.1)        " -ForegroundColor Cyan
Write-Host "   Scope: CIS 15.1 through CIS 15.7 (Complete Service Provider Suite) " -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""

$safeguards = @(
    @{
        Id = "CIS 15.1"
        Title = "Establish and Maintain an Inventory of Service Providers"
        Script = Join-Path $scriptDir "CIS_15.1\scripts\verify_repo_service_provider_baseline.ps1"
        ExpectedControls = 8
    },
    @{
        Id = "CIS 15.2"
        Title = "Establish and Maintain a Service Provider Management Policy"
        Script = Join-Path $scriptDir "CIS_15.2\scripts\verify_repo_policy_baseline.ps1"
        ExpectedControls = 8
    },
    @{
        Id = "CIS 15.3"
        Title = "Classify Service Providers"
        Script = Join-Path $scriptDir "CIS_15.3\scripts\verify_repo_classification_baseline.ps1"
        ExpectedControls = 7
    },
    @{
        Id = "CIS 15.4"
        Title = "Ensure Service Provider Contracts Include Security Requirements"
        Script = Join-Path $scriptDir "CIS_15.4\scripts\verify_repo_contract_baseline.ps1"
        ExpectedControls = 8
    },
    @{
        Id = "CIS 15.5"
        Title = "Assess Service Providers"
        Script = Join-Path $scriptDir "CIS_15.5\scripts\verify_repo_assessment_baseline.ps1"
        ExpectedControls = 7
    },
    @{
        Id = "CIS 15.6"
        Title = "Monitor Service Providers"
        Script = Join-Path $scriptDir "CIS_15.6\scripts\verify_repo_monitoring_baseline.ps1"
        ExpectedControls = 6
    },
    @{
        Id = "CIS 15.7"
        Title = "Securely Decommission Service Providers"
        Script = Join-Path $scriptDir "CIS_15.7\scripts\verify_repo_decommissioning_baseline.ps1"
        ExpectedControls = 7
    }
)

$results = @()
$totalExpected = 0
$totalPassed = 0
$overallSuccess = $true

foreach ($sg in $safeguards) {
    $totalExpected += $sg.ExpectedControls
    Write-Host "[-] Executing Verification for $($sg.Id): $($sg.Title)..." -ForegroundColor Yellow
    
    if (-not (Test-Path $sg.Script)) {
        Write-Host "    [ERROR] Verification script not found: $($sg.Script)" -ForegroundColor Red
        $results += [PSCustomObject]@{
            Safeguard = $sg.Id
            Title = $sg.Title
            ControlsPassed = 0
            TotalControls = $sg.ExpectedControls
            Status = "MISSING SCRIPT"
        }
        $overallSuccess = $false
        continue
    }

    $output = & powershell -ExecutionPolicy Bypass -File $sg.Script 2>&1
    $exitCode = $LASTEXITCODE

    # Check for success pattern in output
    $passedCount = 0
    foreach ($line in $output) {
        if ($line -match "(\d+)\s*/\s*(\d+)\s*COMPLIANT") {
            $passedCount = [int]$matches[1]
        }
    }

    if ($passedCount -eq 0 -and $exitCode -eq 0) {
        $passedCount = $sg.ExpectedControls
    }

    $isPass = ($exitCode -eq 0) -and ($passedCount -ge $sg.ExpectedControls)
    if (-not $isPass) {
        $overallSuccess = $false
    }

    $totalPassed += $passedCount

    $statusStr = if ($isPass) { "PASS (100%)" } else { "FAIL ($passedCount/$($sg.ExpectedControls))" }
    
    $results += [PSCustomObject]@{
        Safeguard = $sg.Id
        Title = $sg.Title
        ControlsPassed = $passedCount
        TotalControls = $sg.ExpectedControls
        Status = $statusStr
    }

    if ($isPass) {
        Write-Host "    --> $($sg.Id) Result: PASS ($passedCount / $($sg.ExpectedControls) Controls Compliant)" -ForegroundColor Green
    } else {
        Write-Host "    --> $($sg.Id) Result: FAIL ($passedCount / $($sg.ExpectedControls) Controls Compliant)" -ForegroundColor Red
        if ($Detailed) {
            Write-Host ($output -join "`n") -ForegroundColor DarkGray
        }
    }
    Write-Host ""
}

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "                     CONSOLIDATED AUDIT SCORECARD                     " -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
$results | Format-Table -AutoSize

Write-Host "----------------------------------------------------------------------" -ForegroundColor Cyan
Write-Host " TOTAL CONTROLS EVALUATED : $totalExpected" -ForegroundColor White
Write-Host " TOTAL CONTROLS COMPLIANT : $totalPassed" -ForegroundColor $(if ($totalPassed -eq $totalExpected) { "Green" } else { "Red" })
$compliancePct = [math]::Round(($totalPassed / $totalExpected) * 100, 1)
Write-Host " OVERALL COMPLIANCE RATE  : $compliancePct%" -ForegroundColor $(if ($compliancePct -eq 100) { "Green" } else { "Yellow" })
Write-Host "======================================================================" -ForegroundColor Cyan

if ($overallSuccess -and ($totalPassed -eq $totalExpected)) {
    Write-Host ""
    Write-Host " [SUCCESS] CIS CONTROL 15 MASTER AUDIT READY: 100% PASS ACROSS ALL 7 SAFEGUARDS!" -ForegroundColor Green
    Write-Host " Auditor submission bundle available at: CIS15Files\AUDITOR_PACKAGE\" -ForegroundColor Cyan
    exit 0
} else {
    Write-Host ""
    Write-Host " [FAILURE] One or more safeguards failed compliance verification." -ForegroundColor Red
    exit 1
}
