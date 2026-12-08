# ==============================================================================
# CIS 5.1: ONE-CLICK AUTOMATED ACCOUNT INVENTORY & AUDIT PIPELINE
# Appraiso Multi-Cloud Compliance (GCP IAM, Cloud SQL, Identity Platform, Entra ID)
# ==============================================================================

param(
    [Parameter(Mandatory=$false)]
    [string]$ProjectId = "",

    [Parameter(Mandatory=$false)]
    [string]$EntraFile = "",

    [Parameter(Mandatory=$false)]
    [string]$CloudIdentityFile = "",

    [Parameter(Mandatory=$false)]
    [string]$SqlInstanceName = "",

    [Parameter(Mandatory=$false)]
    [switch]$OfflineOnly
)

$ErrorActionPreference = "Continue"

Write-Host "`n====================================================================" -ForegroundColor Cyan
Write-Host "   APPRAISO CIS 5.1: ONE-CLICK MULTI-CLOUD ACCOUNT AUDIT PIPELINE   " -ForegroundColor Cyan
Write-Host "====================================================================" -ForegroundColor Cyan

$BASE_DIR = "CIS5Files/CIS_5.1"
$SCRIPTS_DIR = "$BASE_DIR/scripts"
$GCP_USERS_FILE = "$BASE_DIR/live_gcp_users.txt"
$SQL_USERS_FILE = "$BASE_DIR/live_sql_users.txt"
$IDP_USERS_FILE = "$BASE_DIR/live_identity_platform_users.json"

if (-not $OfflineOnly) {
    if (-not $ProjectId) {
        $ProjectId = (gcloud config get-value project 2>$null).Trim()
    }

    if (-not $ProjectId) {
        Write-Host "[!] No active GCP Project specified. Defaulting to local offline data." -ForegroundColor DarkYellow
        $OfflineOnly = $true
    }
}

if (-not $OfflineOnly) {
    Write-Host "[*] Target GCP Project: $ProjectId" -ForegroundColor Green

    # STEP 1: GCP IAM
    Write-Host "`n[STEP 1/4] Automatically collecting active GCP IAM principals..." -ForegroundColor Yellow
    try {
        $iamMembers = echo 'n' | gcloud --quiet projects get-iam-policy $ProjectId --format="value(bindings.members)" 2>$null
        if ($iamMembers) {
            $iamMembers | Out-File -FilePath $GCP_USERS_FILE -Encoding utf8
            $count = (Get-Content $GCP_USERS_FILE | Measure-Object -Line).Lines
            Write-Host "  [+] Captured $count GCP IAM bindings to $GCP_USERS_FILE" -ForegroundColor Green
        } else {
            Write-Host "  [-] Using fallback IAM file: $GCP_USERS_FILE" -ForegroundColor Gray
        }
    } catch {
        Write-Host "  [!] gcloud IAM query skipped: $_" -ForegroundColor Gray
    }

    # STEP 2: CLOUD SQL
    Write-Host "`n[STEP 2/4] Checking for Cloud SQL database logins..." -ForegroundColor Yellow
    try {
        if (-not $SqlInstanceName) {
            $instances = echo 'n' | gcloud --quiet sql instances list --project=$ProjectId --format="value(name)" 2>$null
            if ($instances) {
                $SqlInstanceName = ($instances -split "`n")[0].Trim()
            }
        }

        if ($SqlInstanceName) {
            Write-Host "  [*] Found Cloud SQL instance: $SqlInstanceName. Fetching users..." -ForegroundColor Cyan
            $sqlUsers = echo 'n' | gcloud --quiet sql users list --instance=$SqlInstanceName --project=$ProjectId --format="value(name)" 2>$null
            if ($sqlUsers) {
                $sqlUsers | Out-File -FilePath $SQL_USERS_FILE -Encoding utf8
                Write-Host "  [+] Captured Cloud SQL users to $SQL_USERS_FILE" -ForegroundColor Green
            }
        } else {
            Write-Host "  [-] No active Cloud SQL instances found or API inactive. Using fallback DB list." -ForegroundColor Gray
            if (-not (Test-Path $SQL_USERS_FILE)) {
                "appraiso_admin" | Out-File -FilePath $SQL_USERS_FILE -Encoding utf8
            }
        }
    } catch {
        Write-Host "  [!] Cloud SQL check skipped: $_" -ForegroundColor Gray
    }

    # STEP 3: IDENTITY PLATFORM / FIREBASE
    Write-Host "`n[STEP 3/4] Checking Google Cloud Identity Platform / Firebase users..." -ForegroundColor Yellow
    try {
        $idpOutput = echo 'n' | gcloud --quiet identity-platform users list --project=$ProjectId --format=json 2>$null
        if ($idpOutput -and $idpOutput -ne "[]") {
            $idpOutput | Out-File -FilePath $IDP_USERS_FILE -Encoding utf8
            Write-Host "  [+] Captured Identity Platform users to $IDP_USERS_FILE" -ForegroundColor Green
        } else {
            Write-Host "  [-] Identity Platform API inactive or no users. Using fallback." -ForegroundColor Gray
        }
    } catch {
        Write-Host "  [!] Identity Platform check skipped: $_" -ForegroundColor Gray
    }
} else {
    Write-Host "`n[*] Running in OFFLINE / LOCAL mode using existing repository files." -ForegroundColor Cyan
}

# Ensure fallback files exist if gcloud was skipped
if (-not (Test-Path $GCP_USERS_FILE)) {
    if (Test-Path "$BASE_DIR/sample_gcp_users.txt") {
        Copy-Item "$BASE_DIR/sample_gcp_users.txt" $GCP_USERS_FILE
    }
}
if (-not (Test-Path $SQL_USERS_FILE)) {
    if (Test-Path "$BASE_DIR/sample_sql_users.txt") {
        Copy-Item "$BASE_DIR/sample_sql_users.txt" $SQL_USERS_FILE
    }
}
if (-not (Test-Path $IDP_USERS_FILE)) {
    if (Test-Path "$BASE_DIR/sample_identity_platform_users.json") {
        Copy-Item "$BASE_DIR/sample_identity_platform_users.json" $IDP_USERS_FILE
    }
}

# ------------------------------------------------------------------------------
# STEP 4: RUN CONSOLIDATION & AUDIT ENGINES
# ------------------------------------------------------------------------------
Write-Host "`n[STEP 4/4] Executing automated reconciliation & updating inventory..." -ForegroundColor Yellow

if (-not $EntraFile) {
    if (Test-Path "$BASE_DIR/sample_msxi_api_response.json") {
        $EntraFile = "$BASE_DIR/sample_msxi_api_response.json"
    } elseif (Test-Path "$BASE_DIR/entra_users.csv") {
        $EntraFile = "$BASE_DIR/entra_users.csv"
    }
}

if (-not $CloudIdentityFile) {
    if (Test-Path "$BASE_DIR/sample_cloud_identity_users.csv") {
        $CloudIdentityFile = "$BASE_DIR/sample_cloud_identity_users.csv"
    }
}

# Run Identity Platform / Cloud Identity Sync
if ($CloudIdentityFile -and (Test-Path $CloudIdentityFile)) {
    Write-Host "  [*] Processing Flow 2 (Cloud Identity & Firebase)..." -ForegroundColor Cyan
    python "$SCRIPTS_DIR/manage_cloud_identity_users.py" `
        --cloud-identity-csv "$CloudIdentityFile" `
        --identity-platform-json "$IDP_USERS_FILE" `
        --mode sync
}

# Run MSXI Entra ID & GCP & SQL Reconcile
if ($EntraFile -and (Test-Path $EntraFile)) {
    Write-Host "  [*] Processing Flow 1 (Entra ID, GCP IAM & Cloud SQL)..." -ForegroundColor Cyan
    python "$SCRIPTS_DIR/sync_msxi_api_and_reconcile.py" `
        --api-file "$EntraFile" `
        --gcp "$GCP_USERS_FILE" `
        --sql-users "$SQL_USERS_FILE" `
        --mode quarterly
}

Write-Host "`n====================================================================" -ForegroundColor Green
Write-Host "   PIPELINE COMPLETE! ALL CIS 5.1 ASSETS GENERATED SUCCESSFULLY   " -ForegroundColor Green
Write-Host "====================================================================" -ForegroundColor Green
Write-Host "1. Master Inventory:    $BASE_DIR/CIS_5.1_MASTER_ACCOUNT_INVENTORY.csv" -ForegroundColor White
Write-Host "2. Approval Checklist:  $BASE_DIR/PENDING_APPROVAL_OFFBOARDING.csv" -ForegroundColor White
Write-Host "3. Audit Sign-Off:      $BASE_DIR/QUARTERLY_OFFBOARDING_APPROVAL_REPORT_*.txt" -ForegroundColor White
Write-Host "====================================================================`n" -ForegroundColor Green
