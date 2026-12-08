# CIS Control 11: Data Recovery
## Appraiso Security Governance & Safeguard Implementations

This directory houses the compliance assets, formal policies, recovery matrices, auditor reports, and automated audit scripts for **CIS Critical Security Control 11 (Data Recovery)**.

> **CIS Control 11 Goal:** Establish and maintain data recovery practices sufficient to restore in-scope enterprise assets to a pre-incident and trusted state.

---

## Safeguard Roadmap (CIS Controls v8 / v8.1)

| Safeguard | Title | IG | Implementation Status | Path | Master Guide |
| :--- | :--- | :---: | :--- | :--- | :--- |
| **CIS 11.1** | **Establish and Maintain a Data Recovery Process** | IG1 | **Active & Baseline Verified** | [`CIS_11.1/`](./CIS_11.1/) | [CIS 11.1 Start Here](./CIS_11.1/START_HERE.md) |
| **CIS 11.2** | **Perform Automated Backups** | IG1 | **Active & Baseline Verified** | [`CIS_11.2/`](./CIS_11.2/) | [CIS 11.2 Start Here](./CIS_11.2/START_HERE.md) |
| **CIS 11.3** | **Protect Recovery Data** | IG1 | **Active & Baseline Verified** | [`CIS_11.3/`](./CIS_11.3/) | [CIS 11.3 Start Here](./CIS_11.3/START_HERE.md) |
| **CIS 11.4** | **Establish and Maintain an Isolated Instance of Recovery Data** | IG1 | **Active & Baseline Verified** | [`CIS_11.4/`](./CIS_11.4/) | [CIS 11.4 Start Here](./CIS_11.4/START_HERE.md) |
| **CIS 11.5** | **Test Data Recovery** | IG2 | **Active & Baseline Verified** | [`CIS_11.5/`](./CIS_11.5/) | [CIS 11.5 Start Here](./CIS_11.5/START_HERE.md) |

---

### Active Safeguard Folders
* 👉 **[`CIS11Files/CIS_11.1/`](./CIS_11.1/)** — [🌟 Start Here (CIS 11.1 Guide)](./CIS_11.1/START_HERE.md) | [Auditor CSV](./CIS_11.1/CIS_11_1_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_11.1/Appraiso_CIS_11.1_Data_Recovery_Process.docx)
* 👉 **[`CIS11Files/CIS_11.2/`](./CIS_11.2/)** — [🌟 Start Here (CIS 11.2 Guide & Next Week Rollout)](./CIS_11.2/START_HERE.md) | [Auditor CSV](./CIS_11.2/CIS_11_2_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_11.2/Appraiso_CIS_11.2_Perform_Automated_Backups.docx)
* 👉 **[`CIS11Files/CIS_11.3/`](./CIS_11.3/)** — [🌟 Start Here (CIS 11.3 Guide & Protection Matrix)](./CIS_11.3/START_HERE.md) | [Auditor CSV](./CIS_11.3/CIS_11_3_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_11.3/Appraiso_CIS_11.3_Protect_Recovery_Data.docx)
* 👉 **[`CIS11Files/CIS_11.4/`](./CIS_11.4/)** — [🌟 Start Here (CIS 11.4 Guide & Isolated Vault)](./CIS_11.4/START_HERE.md) | [Auditor CSV](./CIS_11.4/CIS_11_4_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_11.4/Appraiso_CIS_11.4_Isolated_Recovery_Instance.docx)
* 👉 **[`CIS11Files/CIS_11.5/`](./CIS_11.5/)** — [🌟 Start Here (CIS 11.5 Guide & Quarterly Drills)](./CIS_11.5/START_HERE.md) | [Auditor CSV](./CIS_11.5/CIS_11_5_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_11.5/Appraiso_CIS_11.5_Test_Data_Recovery.docx)

---

## Quick 1-Click Commands

### 1. Generate Auditor Proof CSV & Verify Terraform Baseline (Offline)
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.1\scripts\verify_repo_recovery_baseline.ps1"
```

### 2. Run Live GCP Readiness Audit
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS11Files\CIS_11.1\scripts\audit_cis_11_1_readiness.ps1" -ProjectId "newaiproject-510015"
```
