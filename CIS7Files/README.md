# CIS Control 7: Continuous Vulnerability Management
## Appraiso Security Governance & Safeguard Implementations

This directory houses the compliance assets, formal policies, vulnerability scanning configurations, patch management specs, remediation SLAs, auditor reports, and automated verification scripts for **CIS Critical Security Control 7 (Continuous Vulnerability Management)**.

> **CIS Control 7 Goal:** Develop a plan to continually assess and track vulnerabilities on all enterprise assets within the enterprise's infrastructure, in order to remediate and minimize the window of opportunity for attackers. Monitor sources for new threat and vulnerability information to ensure that the enterprise can proactively defend against attacks.

---

## Safeguard Roadmap (CIS Controls v8 / v8.1)

| Safeguard | Title | IG | Asset Type | Implementation Status | Path |
| :--- | :--- | :---: | :--- | :--- | :--- |
| **CIS 7.1** | **Establish and Maintain a Vulnerability Management Process** | IG1 | Applications / OS | **Active & Baseline Verified** | [`CIS_7.1/`](./CIS_7.1/) |
| **CIS 7.2** | **Establish and Maintain a Remediation Process** | IG1 | Applications / OS | **Active & Baseline Verified** | [`CIS_7.2/`](./CIS_7.2/) |
| **CIS 7.3** | **Perform Automated Operating System Patch Management** | IG1 | Devices / OS | **Active & Baseline Verified** | [`CIS_7.3/`](./CIS_7.3/) |
| **CIS 7.4** | **Perform Automated Application Patch Management** | IG1 | Applications | **Active & Baseline Verified** | [`CIS_7.4/`](./CIS_7.4/) |
| **CIS 7.5** | **Perform Automated Vulnerability Scans of Internal Enterprise Assets** | IG2 | Devices / Network | **Active & Baseline Verified** | [`CIS_7.5/`](./CIS_7.5/) |
| **CIS 7.6** | **Perform Automated Vulnerability Scans of Externally-Exposed Enterprise Assets** | IG2 | Network / Cloud | **Active & Baseline Verified** | [`CIS_7.6/`](./CIS_7.6/) |
| **CIS 7.7** | **Remediate Detected Vulnerabilities** | IG2 | Applications / OS | **Active & Baseline Verified** | [`CIS_7.7/`](./CIS_7.7/) |

---

### Active Safeguard Folders & Auditor Package
* 📦 **[`CIS7Files/AUDITOR_PACKAGE/`](./AUDITOR_PACKAGE/)** — **[🌟 COMPLETE AUDITOR SUBMISSION PACKAGE (ZIP / SUBMIT READY)](./AUDITOR_PACKAGE/README_FOR_AUDITOR.md)**
* 👉 **[`CIS7Files/CIS_7.1/`](./CIS_7.1/)** — [🌟 Start Here (CIS 7.1 Guide)](./CIS_7.1/START_HERE.md) | [Auditor CSV](./CIS_7.1/CIS_7_1_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.1/Appraiso_CIS_7.1_Vulnerability_Management_Process.docx)
* 👉 **[`CIS7Files/CIS_7.2/`](./CIS_7.2/)** — [🌟 Start Here (CIS 7.2 Guide)](./CIS_7.2/START_HERE.md) | [Auditor CSV](./CIS_7.2/CIS_7_2_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.2/Appraiso_CIS_7.2_Remediation_Process.docx)
* 👉 **[`CIS7Files/CIS_7.3/`](./CIS_7.3/)** — [🌟 Start Here (CIS 7.3 Guide)](./CIS_7.3/START_HERE.md) | [Auditor CSV](./CIS_7.3/CIS_7_3_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.3/Appraiso_CIS_7.3_OS_Patch_Management.docx)
* 👉 **[`CIS7Files/CIS_7.4/`](./CIS_7.4/)** — [🌟 Start Here (CIS 7.4 Guide)](./CIS_7.4/START_HERE.md) | [Auditor CSV](./CIS_7.4/CIS_7_4_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.4/Appraiso_CIS_7.4_Application_Patch_Management.docx)
* 👉 **[`CIS7Files/CIS_7.5/`](./CIS_7.5/)** — [🌟 Start Here (CIS 7.5 Guide)](./CIS_7.5/START_HERE.md) | [Auditor CSV](./CIS_7.5/CIS_7_5_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.5/Appraiso_CIS_7.5_Internal_Vulnerability_Scans.docx)
* 👉 **[`CIS7Files/CIS_7.6/`](./CIS_7.6/)** — [🌟 Start Here (CIS 7.6 Guide)](./CIS_7.6/START_HERE.md) | [Auditor CSV](./CIS_7.6/CIS_7_6_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.6/Appraiso_CIS_7.6_External_Vulnerability_Scans.docx)
* 👉 **[`CIS7Files/CIS_7.7/`](./CIS_7.7/)** — [🌟 Start Here (CIS 7.7 Guide)](./CIS_7.7/START_HERE.md) | [Auditor CSV](./CIS_7.7/CIS_7_7_AUDITOR_EVIDENCE.csv) | [Word Doc](./CIS_7.7/Appraiso_CIS_7.7_Vulnerability_Remediation_Execution.docx)

---

## Quick 1-Click Commands

### 1. Generate Auditor Proof CSV & Verify Baseline (Offline)
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.1\scripts\verify_repo_vulnerability_baseline.ps1"
```

### 2. Run Local / CI Trivy Container Scan
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.1\scripts\scan_cloudrun_trivy.ps1"
```

### 3. Run Live GCP Readiness Audit
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.1\scripts\audit_cis_7_1_gcp_readiness.ps1" -ProjectId "newaiproject-510015"
```
