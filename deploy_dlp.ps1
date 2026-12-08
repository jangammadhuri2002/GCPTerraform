# ==============================================================================
# Deploy Sensitive Data Protection (SDP) Resources in GCP
# Project: newaiproject-510015 | Location: us-central1
# ==============================================================================

param(
    [string]$ProjectId = "newaiproject-510015",
    [string]$Region = "us-central1"
)

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Deploying Sensitive Data Protection (DLP) Resources" -ForegroundColor Cyan
Write-Host " Project: $ProjectId | Region: $Region" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Obtain Auth Token
$token = (gcloud auth print-access-token).Trim()
$headers = @{
    "Authorization"      = "Bearer $token"
    "X-Goog-User-Project" = $ProjectId
    "Content-Type"       = "application/json"
}

# 2. Deploy Inspect Template
Write-Host "[*] Step 1: Creating/Updating Inspect Template..." -ForegroundColor Yellow
$templatePayload = @{
    templateId = "appraiso-pii-inspection-template-dev"
    inspectTemplate = @{
        displayName = "appraiso-pii-inspection-template-dev"
        description = "Inspect template for Appraiso PII discovery (CIS 3.2, 3.7, 3.13)"
        inspectConfig = @{
            infoTypes = @(
                @{ name = "EMAIL_ADDRESS" },
                @{ name = "PERSON_NAME" },
                @{ name = "PHONE_NUMBER" },
                @{ name = "STREET_ADDRESS" },
                @{ name = "US_DRIVERS_LICENSE_NUMBER" },
                @{ name = "US_SOCIAL_SECURITY_NUMBER" },
                @{ name = "CREDIT_CARD_NUMBER" },
                @{ name = "VEHICLE_IDENTIFICATION_NUMBER" }
            )
            minLikelihood = "LIKELY"
            limits = @{
                maxFindingsPerItem    = 100
                maxFindingsPerRequest = 0
            }
        }
    }
} | ConvertTo-Json -Depth 10

$templateUri = "https://dlp.googleapis.com/v2/projects/$ProjectId/locations/$Region/inspectTemplates"

try {
    $templateRes = Invoke-RestMethod -Uri $templateUri -Headers $headers -Method Post -Body $templatePayload
    Write-Host "    [SUCCESS] Created Inspect Template: $($templateRes.name)" -ForegroundColor Green
    $templateName = $templateRes.name
} catch {
    $stream = $_.Exception.Response.GetResponseStream()
    $reader = New-Object System.IO.StreamReader($stream)
    $errDetail = $reader.ReadToEnd()
    if ($errDetail -match "already in use" -or $errDetail -match "ALREADY_EXISTS" -or $_.Exception.Response.StatusCode.value__ -eq 409) {
        Write-Host "    [EXISTS] Inspect template already exists: projects/$ProjectId/locations/$Region/inspectTemplates/appraiso-pii-inspection-template-dev" -ForegroundColor Green
        $templateName = "projects/$ProjectId/locations/$Region/inspectTemplates/appraiso-pii-inspection-template-dev"
    } else {
        Write-Host "    [!] Error creating inspect template: $errDetail" -ForegroundColor Red
        throw $_
    }
}

# 3. Deploy Discovery Config
Write-Host "[*] Step 2: Creating Discovery Config for Cloud Storage..." -ForegroundColor Yellow
$discoveryPayload = @{
    configId = "appraiso-gcs-profiling"
    discoveryConfig = @{
        displayName = "appraiso-gcs-profiling"
        status = "RUNNING"
        targets = @(
            @{
                cloudStorageTarget = @{
                    filter = @{
                        collection = @{
                            includeRegexes = @{
                                patterns = @(
                                    @{
                                        cloudStorageRegex = @{
                                            projectIdRegex = $ProjectId
                                            bucketNameRegex = "$ProjectId-appraiso-(evidence|quarantine)-dev"
                                        }
                                    }
                                )
                            }
                        }
                    }
                    generationCadence = @{
                        refreshFrequency = "UPDATE_FREQUENCY_MONTHLY"
                        inspectTemplateModifiedCadence = @{}
                    }
                }
            },
            @{
                cloudStorageTarget = @{
                    filter = @{
                        others = @{}
                    }
                    generationCadence = @{
                        refreshFrequency = "UPDATE_FREQUENCY_NEVER"
                    }
                }
            }
        )
        inspectTemplates = @(
            $templateName
        )
    }
} | ConvertTo-Json -Depth 15

$discoveryUri = "https://dlp.googleapis.com/v2/projects/$ProjectId/locations/$Region/discoveryConfigs"

try {
    $discoveryRes = Invoke-RestMethod -Uri $discoveryUri -Headers $headers -Method Post -Body $discoveryPayload
    Write-Host "    [SUCCESS] Created Discovery Config: $($discoveryRes.name)" -ForegroundColor Green
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 409) {
        Write-Host "    [EXISTS] Discovery config already exists. Reusing active configuration." -ForegroundColor Green
    } else {
        $stream = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream)
        $errDetail = $reader.ReadToEnd()
        Write-Host "    [!] Error creating discovery config: $errDetail" -ForegroundColor Red
        throw $_
    }
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Sensitive Data Protection Deployment Complete!" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
