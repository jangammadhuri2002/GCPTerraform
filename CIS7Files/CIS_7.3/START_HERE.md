# CIS Safeguard 7.3: Automated Operating System Patch Management
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 7.3: Perform Automated Operating System Patch Management (IG1)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD)

---

## 🌟 Quick 1-Click Verification Command

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies OS patch policies, inventory schedule matrix, Terraform VM Manager patch deployment, Cloud SQL maintenance window, and the Qdrant exclusion fence:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.3\scripts\verify_repo_patch_baseline.ps1"
```

---

## 📁 CIS 7.3 Artifacts Directory Map

```text
CIS7Files/CIS_7.3/
├── START_HERE.md                                         # 🌟 Master implementation & auditor walkthrough
├── APPRAISO_OS_PATCH_MANAGEMENT_POLICY.md               # 📜 Formal Policy & SOP (POL-SEC-CIS-7.3)
├── CIS_7_3_OS_INVENTORY_AND_PATCH_SCHEDULE.csv         # 🗺️ Complete OS inventory & automated patch schedule
├── CIS_7_3_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor-ready compliance proof
├── Appraiso_CIS_7.3_OS_Patch_Management.docx            # 📄 Formal executive Word submission doc
├── Appraiso_CIS_7.3_OS_Patch_Management.html            # 🌐 Printable HTML audit report
├── scripts/
│   └── verify_repo_patch_baseline.ps1                    # 🛠️ Automated compliance audit script
└── terraform/
    └── vm_patch_deployment.tf                            # 🏗️ GCP VM Manager patch deployment with Qdrant fence
```

---

## 🎯 How Automated OS Patching Works in Appraiso

```mermaid
flowchart TD
    subgraph "Weekly Automated Patch Schedule (Sundays)"
        S1["Sunday 02:00 AM UTC<br/>Cloud SQL Automated Maintenance"]
        S2["Sunday 03:00 AM UTC<br/>GCP VM Manager Patch Job"]
    end

    subgraph "Target Workloads"
        W1["Cloud SQL Database Instance"]
        W2["Standard Appraiso VMs<br/>(patch_group = 'automated_patch')"]
        W3["🛡️ Qdrant Vector DB VM<br/>(patch_group = 'gated_manual')"]
    end

    S1 -->|Auto-Patches Engine & OS| W1
    S2 -->|Auto-Updates Security Packages| W2
    S2 -.->|EXCLUDED / BLOCKED BY FENCE| W3
```

1. **Google Cloud VM Manager (`osconfig.googleapis.com`):**  
   Configured in [`infra/vm_patch_deployment.tf`](file:///d:/appraiso-demo/infra/vm_patch_deployment.tf). Runs **every Sunday at 03:00 AM UTC** (exceeding CIS monthly requirements by 4x).
2. **Cloud SQL Managed Maintenance:**  
   Configured in [`infra/sql.tf`](file:///d:/appraiso-demo/infra/sql.tf#L40-L46). Runs **every Sunday at 02:00 AM UTC** on the `stable` update track.
3. **The Smart Qdrant Exclusion Fence:**  
   Qdrant is safeguarded by an automated label filter:
   * Target: `patch_group = "automated_patch"`
   * Exclusion: `patch_group = "gated_manual"`
   * Hard-coded reboot ban: `reboot_config = "NEVER"`.
   * Gated patching requires capturing a Google Cloud Persistent Disk Snapshot before manual off-peak execution.

---

## 🧑‍⚖️ How to Answer the Auditor's Core Questions for CIS 7.3

| Auditor Question | Where is the Evidence? | How to Answer |
| :--- | :--- | :--- |
| **1. "Show me your automated OS patching policy and schedule."** | [`APPRAISO_OS_PATCH_MANAGEMENT_POLICY.md`](./APPRAISO_OS_PATCH_MANAGEMENT_POLICY.md) | "We enforce `POL-SEC-CIS-7.3`. OS patches execute automatically every Sunday at 03:00 UTC via Google Cloud VM Manager, exceeding the monthly requirement." |
| **2. "Show me your inventory of operating systems."** | [`CIS_7_3_OS_INVENTORY_AND_PATCH_SCHEDULE.csv`](./CIS_7_3_OS_INVENTORY_AND_PATCH_SCHEDULE.csv) | "All operating systems (Linux VMs, Cloud SQL, Cloud Run base layers) are mapped with designated patch engines, reboot settings, and rollback provisions." |
| **3. "How do you ensure stateful databases like Qdrant don't get corrupted by midnight reboots?"** | [`terraform/vm_patch_deployment.tf`](./terraform/vm_patch_deployment.tf) | "Qdrant is protected by an automated label fence (`exclusion_labels`) and a hard-coded reboot ban (`reboot_config='NEVER'`), covered under formal exception `EXC-CIS7-QDRANT-01`." |
| **4. "What is your rollback plan if an OS update causes instability?"** | [`APPRAISO_OS_PATCH_MANAGEMENT_POLICY.md § 5`](./APPRAISO_OS_PATCH_MANAGEMENT_POLICY.md#5-rollback--disaster-recovery-provisions) | "VMs restore from daily Persistent Disk Snapshots, Cloud SQL restores via 7-day PITR, and Cloud Run rolls back instantaneously to the previous immutable container revision." |
