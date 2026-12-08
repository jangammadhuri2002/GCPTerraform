# CIS Safeguard 7.2: Vulnerability Remediation Process
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 7.2: Establish and Maintain a Remediation Process (IG1)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD)

---

## 🌟 Quick 1-Click Commands

### 1. Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies remediation policies, monthly governance records, tracking matrix, exception logs, GitHub Issues templates, and GCP SCC mute rules:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.2\scripts\verify_repo_remediation_baseline.ps1"
```

### 2. Audit Alternative 1: GitHub Issues Ticketing Engine
Verifies GitHub Issues templates, labels, and automated ticket creation workflows:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.2\Alternative_1_GitHub_Issues\scripts\manage_github_remediation_tickets.ps1"
```

### 3. Audit Alternative 2: GCP Security Command Center Native Lifecycle
Inspects Google Cloud Security Command Center finding states (`ACTIVE` ➔ `RESOLVED`) and Qdrant mute rules:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.2\Alternative_2_GCP_SCC_Lifecycle\scripts\audit_scc_findings_lifecycle.ps1" -ProjectId "newaiproject-510015"
```

### 4. Dispatch Urgent Critical Vulnerability Alert to Key Decision-Maker
Dispatches an emergency escalation alert for severe CVEs directly to the designated important person:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.2\scripts\send_urgent_critical_alert.ps1" -RecipientEmail "security-lead@appraiso.com" -CveId "CVE-2026-XXXX" -CvssScore "9.8" -AffectedAsset "Cloud Run Backend API"
```

---

## 📁 CIS 7.2 Artifacts Directory Map

```text
CIS7Files/CIS_7.2/
├── START_HERE.md                                         # 🌟 Master implementation & auditor walkthrough
├── APPRAISO_REMEDIATION_PROCESS_POLICY.md               # 📜 Formal Policy & SOP (POL-SEC-CIS-7.2)
├── MONTHLY_REVIEW_RECORD.md                              # ✍️ Formal monthly review signoffs (CIS 7.2 mandate)
├── CIS_7_2_REMEDIATION_TRACKING_MATRIX.csv              # 🗺️ Central tracking matrix across both engines
├── CIS_7_2_EXCEPTION_AND_RISK_ACCEPTANCE_LOG.csv        # 🛡️ Formal exception log (Qdrant hold & controls)
├── CIS_7_2_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor-ready compliance proof
├── Appraiso_CIS_7.2_Remediation_Process.docx            # 📄 Formal executive Word submission doc
├── Appraiso_CIS_7.2_Remediation_Process.html            # 🌐 Printable HTML audit report
├── scripts/
│   ├── verify_repo_remediation_baseline.ps1              # 🛠️ Offline automated compliance audit script
│   └── send_urgent_critical_alert.ps1                    # 🚨 Emergency Critical CVE dispatcher to Key Person
├── Alternative_1_GitHub_Issues/                          # 📁 Alternative 1: Git-native ticketing engine
│   ├── README.md                                         # Complete guide to GitHub Issues tracking
│   ├── issue_templates/
│   │   ├── vulnerability_remediation_ticket.md          # Standard vulnerability issue template
│   │   └── security_exception_ticket.md                  # Operational hold request template
│   ├── workflows/
│   │   └── auto_create_vulnerability_issue.yml          # GitHub Actions auto-ticket creation
│   └── scripts/
│       └── manage_github_remediation_tickets.ps1        # Script to inspect issue templates and labels
└── Alternative_2_GCP_SCC_Lifecycle/                      # 📁 Alternative 2: Cloud-native finding lifecycle
    ├── README.md                                         # Complete guide to GCP SCC finding lifecycle
    ├── terraform/
    │   └── scc_mute_rules.tf                             # SCC Mute Rule for Qdrant operational hold
    └── scripts/
        └── audit_scc_findings_lifecycle.ps1              # Script to query SCC findings & mute configs
```

---

## 🎯 How the Dual-Engine Ticketing System Works

Appraiso eliminated the need for third-party proprietary ticketing software (e.g. Jira/ServiceNow) by implementing a **Dual-Engine Model** that leverages tools Appraiso already possesses:

```mermaid
flowchart TD
    subgraph "Alternative 1: GitHub Issues (Code & Containers)"
        A1["Trivy / Dependabot Finding"]
        A1 --> G1["GitHub Issue with SLA Labels"]
        G1 --> G2["Developer PR: 'Fixes #14'"]
        G2 --> G3["Trivy CI/CD Re-Scan Gate (Passes)"]
        G3 --> G4["PR Merged -> Issue Auto-Closed"]
    end

    subgraph "Alternative 2: GCP SCC (Cloud Infrastructure)"
        A2["Cloud SQL / GCS / IAM Misconfig"]
        A2 --> S1["SCC Finding Marked 'ACTIVE'"]
        S1 --> S2["Terraform / Maintenance Window Patch"]
        S2 --> S3["GCP Scanner Re-Evaluates Asset"]
        S3 --> S4["Finding Auto-Transitions to 'RESOLVED'"]
    end

    subgraph "Monthly Governance Review"
        M["Monthly Review Log (MONTHLY_REVIEW_RECORD.md)"]
    end

    G4 --> M
    S4 --> M
```

1. **Alternative 1 — GitHub Issues (Code & Containers):**
   * Manages Dockerfile base images, Python dependencies, and application code CVEs.
   * Pull Requests link directly to the issue (`Fixes #14`). The CI/CD Trivy gatekeeper ensures the fix is verified before the PR can merge and close the ticket.
2. **Alternative 2 — GCP Security Command Center (Cloud Infrastructure):**
   * Manages Cloud SQL database patches, Cloud Storage permissions, and IAM hygiene.
   * Follows Google Cloud’s cryptographically verified state machine: `ACTIVE` ➔ `RESOLVED`.
   * For the Qdrant hold, a static **Mute Rule** is configured (`scc_mute_rules.tf`) to record the approved exception without alerting fatigue.

---

## 🧑‍⚖️ How to Answer the Auditor's 4 Core Questions for CIS 7.2

| Auditor Question | Where is the Evidence? | How to Answer |
| :--- | :--- | :--- |
| **1. "Show me your formal Remediation Policy and Prioritization Strategy."** | [`APPRAISO_REMEDIATION_PROCESS_POLICY.md`](./APPRAISO_REMEDIATION_PROCESS_POLICY.md) | "We enforce `POL-SEC-CIS-7.2`, which prioritizes by CISA KEV exploitation status, asset exposure, criticality, and CVSS v3.1 base score, with a 72-hour Critical SLA." |
| **2. "What ticketing system do you use to track remediation?"** | [`Alternative_1_GitHub_Issues/`](./Alternative_1_GitHub_Issues/) & [`Alternative_2_GCP_SCC_Lifecycle/`](./Alternative_2_GCP_SCC_Lifecycle/) | "Appraiso uses a Dual-Engine model: GitHub Issues & Dependabot for code and containers, and GCP Security Command Center's native state machine for cloud infrastructure." |
| **3. "How do you handle exceptions like Qdrant?"** | [`CIS_7_2_EXCEPTION_AND_RISK_ACCEPTANCE_LOG.csv`](./CIS_7_2_EXCEPTION_AND_RISK_ACCEPTANCE_LOG.csv) | "Qdrant is logged under exception `EXC-CIS7-QDRANT-01`. It is isolated in a private VPC with no public IP, monitored via SCC mute rule, and patched via snapshot-first off-peak protocol." |
| **4. "Show me proof of monthly reviews."** | [`MONTHLY_REVIEW_RECORD.md`](./MONTHLY_REVIEW_RECORD.md) | "In accordance with CIS 7.2's monthly review mandate, we maintain a signed monthly governance log starting from our November 2026 baseline." |
