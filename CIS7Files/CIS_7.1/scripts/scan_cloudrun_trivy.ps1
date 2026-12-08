<#
.SYNOPSIS
    Runs Trivy Vulnerability Scan on Appraiso Dockerfile and Dependencies (CIS 7.1 / 7.4).
.DESCRIPTION
    Scans the repository or local Docker container for High and Critical vulnerabilities.
    Can execute via local Trivy CLI or fallback to official Trivy Docker container.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\scan_cloudrun_trivy.ps1 -Target "Dockerfile"
#>

[CmdletBinding()]
param (
    [string]$Target = ".",
    [string]$Severity = "CRITICAL,HIGH",
    [switch]$FailOnCritical = $false
)

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "  APPRAISO CIS 7.1: TRIVY CONTAINER & REPO VULNERABILITY SCANNER     " -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
Write-Host "Target Directory : $RepoRoot" -ForegroundColor Yellow
Write-Host "Severity Scope   : $Severity" -ForegroundColor Yellow

$trivyInstalled = Get-Command "trivy" -ErrorAction SilentlyContinue
$dockerInstalled = Get-Command "docker" -ErrorAction SilentlyContinue

if ($trivyInstalled) {
    Write-Host "[INFO] Detected local Trivy CLI. Initiating filesystem scan..." -ForegroundColor Green
    $exitCode = if ($FailOnCritical) { 1 } else { 0 }
    & trivy fs --severity $Severity --exit-code $exitCode $RepoRoot
} elseif ($dockerInstalled) {
    Write-Host "[INFO] Local Trivy CLI not found. Using official aquasec/trivy Docker container..." -ForegroundColor Yellow
    $mountPath = $RepoRoot.Path.Replace("\", "/")
    docker run --rm -v "${RepoRoot}:/workspace" aquasec/trivy fs /workspace --severity $Severity
} else {
    Write-Host "[WARN] Neither Trivy nor Docker CLI was found in system PATH." -ForegroundColor Yellow
    Write-Host "[INFO] In production CI/CD, this scan executes automatically via GitHub Actions:" -ForegroundColor Cyan
    Write-Host "       Workflow File: .github/workflows/vulnerability-scan.yml" -ForegroundColor White
    Write-Host "[INFO] To install Trivy locally on Windows:" -ForegroundColor Cyan
    Write-Host "       winget install AquaSecurity.Trivy  OR  choco install trivy" -ForegroundColor White
}

Write-Host "`n[DONE] Trivy scanner configuration check completed." -ForegroundColor Green
