# CIS Safeguard 7.1: Continuous Vulnerability Management Process
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 7.1: Establish and Maintain a Vulnerability Management Process (IG1)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD)

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies all policies, annual reviews, scoping matrices, GitHub workflows, Cloud SQL maintenance windows, and GCS posture rules, automatically generating the auditor CSV:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.1\scripts\verify_repo_vulnerability_baseline.ps1"
```

### 2. Run Local / Pre-Commit Trivy Container Scan
Scans repository code and Docker container files for Critical/High CVEs:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.1\scripts\scan_cloudrun_trivy.ps1"
```

### 3. Run Live Google Cloud Readiness Audit
Interrogates your live GCP project APIs, Artifact Registry scanning status, Cloud SQL settings, and GCS buckets:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.1\scripts\audit_cis_7_1_gcp_readiness.ps1" -ProjectId "newaiproject-510015"
```

---

## 📁 CIS 7.1 Artifacts Directory Map

```text
CIS7Files/CIS_7.1/
├── START_HERE.md                               # 🌟 This master implementation & auditor guide
├── APPRAISO_VULNERABILITY_MANAGEMENT_POLICY.md  # 📜 Formal Policy & SOP (POL-SEC-CIS-7.1) with CVSS SLAs & Qdrant rules
├── ANNUAL_REVIEW_RECORD.md                     # ✍️ Formal annual review signoff for 2026-2027
├── CIS_7_1_VULNERABILITY_SCOPE_MATRIX.csv      # 🗺️ Complete asset-by-asset scanning & tool inventory
├── CIS_7_1_AUDITOR_EVIDENCE.csv               # 📊 Generated auditor-ready compliance proof
├── scripts/
│   ├── verify_repo_vulnerability_baseline.ps1  # 🛠️ Offline automated compliance audit script
│   ├── scan_cloudrun_trivy.ps1                 # 🛠️ Local/CI Trivy container vulnerability scanner
│   └── audit_cis_7_1_gcp_readiness.ps1         # 🛠️ Live GCP project audit script
└── terraform/
    ├── vulnerability_services.tf               # 🏗️ GCP APIs: Container Analysis, Artifact Registry, SCC, OS Config
    └── cloud_sql_maintenance.tf                # 🏗️ Cloud SQL automated maintenance window template
```

---

## 🔍 Detailed Resource-by-Resource Implementation

### 1. Cloud Run (Serverless Backend API: `appraiso-backend-api`)
* **What We Added:**  
  * Added automated GitHub Actions security workflow: [`.github/workflows/vulnerability-scan.yml`](file:///d:/appraiso-demo/.github/workflows/vulnerability-scan.yml).
  * Created local/CI scan script: [`scripts/scan_cloudrun_trivy.ps1`](file:///d:/appraiso-demo/CIS7Files/CIS_7.1/scripts/scan_cloudrun_trivy.ps1).
* **How We Satisfy Trivy:**  
  * On every pull request and push to `main`, Trivy scans the Dockerfile base OS and dependencies.
  * Formats findings into standardized **SARIF** output and uploads to the GitHub Security tab.
  * Filters and alerts on **CRITICAL** and **HIGH** CVEs, providing a shift-left gate before images are deployed.

---

### 2. Google Artifact Registry & Continuous Background Scanning
* **APIs Enabled:**  
  * `containeranalysis.googleapis.com` (Container Analysis API)
  * `containerscanning.googleapis.com` (On-Demand Scanning API)
  * `artifactregistry.googleapis.com` (Artifact Registry API)
* **How to Prove to the Auditor That GCP Continuously Scans in the Background:**  
  1. **Manifest Extraction:** When a container image is pushed to Artifact Registry, Google automatically parses and indexes the package bill of materials (OS packages, versions, language packages).
  2. **Continuous Background Matching:** Google's vulnerability intelligence service ingests public CVE feeds (NIST NVD, Debian, Ubuntu, Red Hat) continuously. Whenever a new CVE is disclosed, Google compares it against stored image package manifests **without needing you to rebuild the image**.
  3. **Vulnerability Occurrences:** When a match is found, GCP automatically writes a `Vulnerability Occurrence` record.
  * **Proof Command for Auditor:**
    ```bash
    # View active vulnerability occurrences for any stored container image:
    gcloud artifacts docker images list-vulnerabilities <IMAGE_URI> --project=newaiproject-510015
    ```

---

### 3. Qdrant Vector Database VM (`qdrant-*-vm`) — *The Operational Hold*
* **Why Skipped from Automated Scanning / Patching:**  
  * Qdrant holds stateful AI vector embeddings in memory and on disk.
  * Invasive network vulnerability port scanners fuzzing port `6333` can cause memory exhaustion and crash live vehicle appraisal processing.
  * Automated unannounced midnight OS reboots can cause database corruption during embedding writes.
* **How Handled in CIS 7.1:**  
  * Documented as an **Operational Hold / Maintenance-Gated Exception** under `POL-SEC-CIS-7.1 § 5`.
  * **Exempt from auto-reboot**.
  * **Passive inspection only** via GCP VM Manager OS Config agent metadata.
  * **Snapshot-First Protocol:** Any patching requires an on-demand persistent disk snapshot (`gcloud compute disks snapshot`) and off-peak execution approval.

---

### 4. Cloud SQL (Microsoft SQL Server Database)
* **What We Added:**  
  * Added `maintenance_window` block in [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf#L40-L46):
    ```hcl
    maintenance_window {
      day          = 7        # Sunday
      hour         = 2        # 02:00 AM UTC (Off-peak)
      update_track = "stable" # Receive verified security updates
    }
    ```
* **How We Achieve Everything Promised to the Auditor:**  
  * **Private Network Only:** `ipv4_enabled = false` ensures zero internet exposure.
  * **Mandatory TLS:** `ssl_mode = "ENCRYPTED_ONLY"` prevents unencrypted sniffing.
  * **Automated Patching:** Stable updates are automatically deployed during the Sunday 02:00 AM UTC window.
  * **Hardening Flags:** Cross-database chaining and contained database auth are disabled.

---

### 5. Cloud Storage (GCS) & Cloud Security Posture (SCC)
* **What We Added:**  
  * Enabled `securitycenter.googleapis.com` in [`infra/vulnerability_services.tf`](file:///d:/appraiso-demo/infra/vulnerability_services.tf).
  * Storage guardrails in [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf):
    * `public_access_prevention = "enforced"`
    * `uniform_bucket_level_access = true`
* **How We Satisfy the Auditor:**  
  * Cloud misconfigurations are treated as infrastructure vulnerabilities.
  * GCP Security Command Center (SCC) continuously audits bucket ACLs and IAM permissions, generating real-time alerts if any misconfiguration or public leak is detected.

---

## 🚨 Detection vs. Active Handling: How Alerts Pass and Are Handled

> **Auditor Question:** *"Are you only observing vulnerabilities in a dashboard, or are you actively alerting and handling them?"*  
> **Appraiso Response:** We operate an active **closed-loop remediation pipeline** that blocks, alerts, and remediates:

```mermaid
flowchart TD
    subgraph 1. Detection
        D1["Trivy Scan on PR"]
        D2["Container Analysis (Background)"]
        D3["Dependabot (Repo Dependencies)"]
        D4["SCC Posture Scanner (GCP)"]
    end

    subgraph 2. Alerting & Routing
        A1["GitHub Actions: PR Blocker (Exit Code 1)"]
        A2["GCP Pub/Sub: appraiso-vulnerability-alerts"]
        A3["Cloud Monitoring: Email & Webhook Alerts"]
        A4["Dependabot: Automated Security Advisory"]
    end

    subgraph 3. Active Handling & Remediation
        H1["Developer updates base image to unblock PR"]
        H2["Auto-PR created to bump vulnerable package"]
        H3["Cloud SQL auto-patches during Sunday window"]
        H4["Terraform re-apply auto-reverts misconfigurations"]
    end

    D1 --> A1 --> H1
    D2 --> A2 --> A3
    D3 --> A4 --> H2
    D4 --> A2 --> H4
```

### How Each Alert Is Handled:
1. **Cloud Run / Code (Trivy PR Gatekeeper):**
   * *Alert Passed:* GitHub PR status check fails with red `X` and SARIF security annotations.
   * *How Handled:* The Pull Request **cannot merge**. The developer is forced to update the vulnerable base image or package version before deployment.
2. **Open-Source Code Libraries (GitHub Dependabot):**
   * *Alert Passed:* High-priority GitHub notification sent to maintainers.
   * *How Handled:* Dependabot **automatically generates a Pull Request** with the security patch. The engineer verifies tests and merges it.
3. **Artifact Registry (Container Analysis):**
   * *Alert Passed:* GCP Container Analysis publishes Critical CVE occurrences to `google_pubsub_topic.vulnerability_alerts` and triggers a Cloud Monitoring Alert to `security-alerts@appraiso.com`.
   * *How Handled:* Platform engineering triggers a container rebuild using the patched base OS digest within the 72-hour Critical SLA.
4. **Cloud SQL (Database Engine Vulnerabilities):**
   * *Alert Passed:* Google Cloud release advisory for Microsoft SQL Server patches.
   * *How Handled:* **Zero-touch automation.** Google Cloud automatically applies the stable security patch during the pre-configured maintenance window (Sunday 02:00 AM UTC).
5. **Storage / Cloud Misconfigurations (SCC CSPM):**
   * *Alert Passed:* Real-time Security Command Center finding alert to Cloud Pub/Sub and Email.
   * *How Handled:* Terraform CI/CD pipeline re-applies `public_access_prevention = "enforced"`, remediating drift immediately.

---

## 🧑‍⚖️ How to Answer the Auditor's 4 Core Questions

| Auditor Question | Where is the Evidence? | How to Answer |
| :--- | :--- | :--- |
| **1. "Show me your formal Vulnerability Management Policy."** | [`APPRAISO_VULNERABILITY_MANAGEMENT_POLICY.md`](./APPRAISO_VULNERABILITY_MANAGEMENT_POLICY.md) | "We enforce `POL-SEC-CIS-7.1`, defining CVSS v3.1 tiers, CISA KEV criteria, and a strict 72-hour Critical SLA." |
| **2. "Show me the inventory of assets and scanners."** | [`CIS_7_1_VULNERABILITY_SCOPE_MATRIX.csv`](./CIS_7_1_VULNERABILITY_SCOPE_MATRIX.csv) | "All Appraiso assets (Cloud Run, Artifact Registry, Cloud SQL, GCS, GitHub) are inventoried with assigned tools and scanning frequencies." |
| **3. "How do you handle sensitive stateful systems like Qdrant?"** | [`APPRAISO_VULNERABILITY_MANAGEMENT_POLICY.md § 5`](./APPRAISO_VULNERABILITY_MANAGEMENT_POLICY.md#5-operational-exception--the-qdrant-hold-policy) | "Qdrant is covered under an approved operational hold: passive inspection only, zero automated midnight reboots, and snapshot-first patching during off-peak maintenance windows." |
| **4. "Show me proof of annual review."** | [`ANNUAL_REVIEW_RECORD.md`](./ANNUAL_REVIEW_RECORD.md) | "Our governance log confirms the policy was formally reviewed and approved on November 16, 2026, valid through November 2027." |
