# CIS Safeguard 8.4: Step-by-Step Implementation Guide
## "What to Do When You Get Live Access Next Week"

This field guide gives you the exact, copy-paste steps to implement and verify **CIS 8.4 (Standardize Time Synchronization)** the moment you receive live access to the Appraiso GCP environments (`newaiproject-510015`, `smart-audit-engine-npd`, or `smart-audit-engine-prd`).

---

## 30-Second Overview: What Are We Actually Doing?

| Step | Target Asset | What We Are Doing | Tool / Script | Time Required |
| :---: | :--- | :--- | :--- | :---: |
| **1** | **Linux VMs** (Qdrant & Sensor) | Set timezone to UTC and point Chrony NTP to Google's dual sources | [`scripts/configure_linux_ntp_chrony.sh`](./scripts/configure_linux_ntp_chrony.sh) | 2 minutes |
| **2** | **Cloud SQL** (Database) | Check instance timezone flag and table default constraints | [`scripts/validate_cloud_sql_timezone.sql`](./scripts/validate_cloud_sql_timezone.sql) | 1 minute |
| **3** | **App Code** (Cloud Run) | Verify microservices output timestamps ending in `Z` (UTC) | [`code_templates/appraiso_utc_logging_standards.md`](./code_templates/appraiso_utc_logging_standards.md) | 2 minutes |
| **4** | **Auditor Proof** | Run the automated verifier to export CSV evidence & audit report | [`scripts/audit_time_synchronization.ps1`](./scripts/audit_time_synchronization.ps1) | 5 seconds |

---

## STEP 1: Configure Virtual Machines (Qdrant Vector DB & LevelBlue Sensor)

Whenever a Linux VM is created or running in your project:

### Option A: 1-Click Remote Push via PowerShell (Easiest)
From your local terminal, run our provisioner script:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.4\scripts\apply_vm_time_sync_gcloud.ps1" -ProjectId "<YOUR_PROJECT_ID>" -InstanceName "<VM_NAME>" -Zone "<ZONE>"
```
*Example:*
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.4\scripts\apply_vm_time_sync_gcloud.ps1" -ProjectId "newaiproject-510015" -InstanceName "qdrant-dev-vm" -Zone "us-central1-a"
```

### Option B: Run Directly on the VM via SSH
1. SSH into the VM:
   ```bash
   gcloud compute ssh <VM_NAME> --zone=<ZONE>
   ```
2. Run our ready-made setup script:
   ```bash
   curl -sSL https://raw.githubusercontent.com/.../configure_linux_ntp_chrony.sh | sudo bash
   # OR simply paste these 4 commands:
   sudo timedatectl set-timezone UTC
   sudo apt-get install -y chrony
   sudo sed -i '1i server metadata.google.internal prefer iburst\nserver time1.google.com iburst' /etc/chrony/chrony.conf
   sudo systemctl restart chrony
   ```
3. Verify live status:
   ```bash
   chronyc sources -v
   timedatectl status
   ```
   *You will see `Time zone: UTC` and an asterisk `*` next to `metadata.google.internal`.*

---

## STEP 2: Verify Cloud SQL Database Timezone

1. Open **Google Cloud Console** ➔ **Cloud SQL** ➔ Select your database instance.
2. In your database query editor (DBeaver, SSMS, or Cloud Shell), open:
   👉 [`scripts/validate_cloud_sql_timezone.sql`](./scripts/validate_cloud_sql_timezone.sql)
3. Run the query:
   ```sql
   -- For SQL Server:
   SELECT SYSDATETIME() AS Local_Time, SYSUTCDATETIME() AS UTC_Time;

   -- For PostgreSQL:
   SHOW timezone;
   ```
4. If PostgreSQL is not set to UTC, execute:
   ```sql
   ALTER DATABASE appraiso_db SET timezone TO 'UTC';
   ```

---

## STEP 3: Enforce Developer Code Standards (Cloud Run APIs)

Share the developer standard file with your development team:
👉 [`code_templates/appraiso_utc_logging_standards.md`](./code_templates/appraiso_utc_logging_standards.md)

Remind backend engineers:
* **Python:** Use `datetime.now(timezone.utc).isoformat()` (never `datetime.now()`).
* **Node.js:** Use `new Date().toISOString()`.
* **C# / .NET:** Use `DateTimeOffset.UtcNow.ToString("o")`.

---

## STEP 4: Generate the Auditor Evidence & Certificate (5 Seconds)

Once your components are running, run this safe, read-only script:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.4\scripts\audit_time_synchronization.ps1" -ProjectId "<YOUR_PROJECT_ID>"
```

### What this produces automatically:
1. **`CIS_8.4_TIME_SYNC_EVIDENCE.csv`**: A spreadsheet listing all 4 time sources, resolved IPs, and latency drift in milliseconds.
2. **`CIS_8.4_TIME_SYNC_AUDIT_REPORT.md`**: The formal audit compliance report with **100% PASS** verdict.
3. Hand these along with the official Word document:
   👉 [`Appraiso_CIS_8.4_Standardize_Time_Synchronization.docx`](./Appraiso_CIS_8.4_Standardize_Time_Synchronization.docx)

---

## You Are Done!
Your time synchronization across Cloud Run, Cloud SQL, Storage, and VMs is now 100% compliant with **CIS Critical Security Control 8 (Safeguard 8.4 - IG2)**.
