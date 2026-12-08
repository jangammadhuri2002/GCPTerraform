# CIS Safeguard 7.4: Automated Application Patch Management
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 7.4: Perform Automated Application Patch Management (IG1)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD), Cloud Run microservices, CI/CD pipelines, and application dependencies.

---

## 🌟 Quick 1-Click Verification Command

### Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies application patch policies, inventory schedule matrix, Dependabot ecosystem configuration, Docker container requirements integration, and the Qdrant application pinning fence:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.4\scripts\verify_repo_app_patch_baseline.ps1"
```

---

## 📁 CIS 7.4 Artifacts Directory Map

```text
CIS7Files/CIS_7.4/
├── START_HERE.md                                         # 🌟 Master implementation & auditor walkthrough
├── APPRAISO_APP_PATCH_MANAGEMENT_POLICY.md               # 📜 Formal Policy & SOP (POL-SEC-CIS-7.4)
├── CIS_7_4_APP_INVENTORY_AND_PATCH_SCHEDULE.csv         # 🗺️ Complete application inventory & automated patch schedule
├── CIS_7_4_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor-ready compliance proof (100% PASS)
├── Appraiso_CIS_7.4_Application_Patch_Management.docx   # 📄 Formal executive Word submission doc
├── Appraiso_CIS_7.4_Application_Patch_Management.html   # 🌐 Printable HTML audit report
├── generate_cis7_4_standalone_doc.py                    # 🐍 Python engine generating executive Word & HTML reports
└── scripts/
    └── verify_repo_app_patch_baseline.ps1               # 🛠️ Automated compliance audit script
```

---

## 🎯 How Automated Application Patching Works in Appraiso

```mermaid
flowchart TD
    subgraph "Weekly Automated Dependency Check (Mondays 04:00 UTC)"
        D1["GitHub Dependabot Engine<br/>(.github/dependabot.yml)"]
    end

    subgraph "Monitored Ecosystems"
        E1["Python pip Dependencies<br/>(requirements.txt)"]
        E2["Docker Container Images<br/>(Dockerfile)"]
        E3["Terraform IaC Providers<br/>(infra/*.tf)"]
        E4["GitHub Actions CI/CD<br/>(.github/workflows/*.yml)"]
    end

    subgraph "CI/CD Gatekeeper & Validation"
        PR["Automated Pull Request Generated"]
        TRIVY["Trivy Vulnerability Scan<br/>(exit-code 1 on CRITICAL)"]
        MERGE["Staging Validation & Safe Merge"]
    end

    subgraph "Target Workloads & Rollback"
        CR["Cloud Run Production Service<br/>(Instant Revision Rollback)"]
        QD["🛡️ Qdrant Vector DB<br/>(Pinned: v1.12.x / Ignored by Dependabot)"]
    end

    D1 -->|Scans Weekly| E1
    D1 -->|Scans Weekly| E2
    D1 -->|Scans Weekly| E3
    D1 -->|Scans Weekly| E4

    E1 & E2 & E3 & E4 --> PR
    PR --> TRIVY
    TRIVY -->|Pass Clean Scan| MERGE
    MERGE -->|CD Automated Deploy| CR

    D1 -.->|BLOCKED / IGNORED BY DEPENDABOT RULE| QD
```

1. **Automated Dependency Detection (GitHub Dependabot):**  
   Configured in [`.github/dependabot.yml`](file:///d:/appraiso-demo/.github/dependabot.yml). Runs **every Monday at 04:00 AM UTC** across Python packages (`pip`), container base images (`docker`), cloud infrastructure modules (`terraform`), and automation workflows (`github-actions`), exceeding the monthly CIS requirement by 4x.
2. **Automated CI/CD Vulnerability Gatekeeper (Trivy PR Gate):**  
   Configured in [`.github/workflows/vulnerability-scan.yml`](file:///d:/appraiso-demo/.github/workflows/vulnerability-scan.yml). Any pull request created by Dependabot is automatically scanned by Trivy before merging. If a newly patched package contains any unresolved Critical CVE, the build fails and blocks the PR from merging.
3. **The Smart Qdrant Version Pinning Fence:**  
   Qdrant Vector DB is intentionally pinned to stable tested release `v1.12.x` and excluded from unattended automated upgrades via Dependabot `ignore` directive:
   * Target package: `qdrant/qdrant`
   * Risk Acceptance: Logged in [Exception Register `EXC-CIS7-QDRANT-01`](file:///d:/appraiso-demo/CIS7Files/CIS_7.2/CIS_7_2_EXCEPTION_AND_RISK_ACCEPTANCE_LOG.csv).
   * Upgrades require an off-peak staging migration runbook verifying vector index schema compatibility before production deployment.
4. **Cloud Run Zero-Downtime Rollback:**  
   Application container updates deploy as new immutable Cloud Run revisions. If any post-deployment regression occurs, traffic can be diverted back to the previous known-good revision in under 5 seconds with zero data loss.

---

## 🧑‍⚖️ How to Answer the Auditor's Core Questions for CIS 7.4

| Auditor Question | Where is the Evidence? | How to Answer |
| :--- | :--- | :--- |
| **1. "Show me your automated application patch management policy."** | [`APPRAISO_APP_PATCH_MANAGEMENT_POLICY.md`](./APPRAISO_APP_PATCH_MANAGEMENT_POLICY.md) | "We enforce policy `POL-SEC-CIS-7.4`. Application patches, dependencies, and container base images are checked automatically every Monday at 04:00 UTC via GitHub Dependabot, exceeding the monthly requirement." |
| **2. "Show me your inventory of application packages and runtime ecosystems."** | [`CIS_7_4_APP_INVENTORY_AND_PATCH_SCHEDULE.csv`](./CIS_7_4_APP_INVENTORY_AND_PATCH_SCHEDULE.csv) | "All application dependencies (Python pip, Docker containers, Terraform providers, GitHub Actions) are inventoried with designated automation tools, schedules, and rollback mechanisms." |
| **3. "How do you verify that automated dependency updates don't introduce new security vulnerabilities?"** | [`.github/workflows/vulnerability-scan.yml`](../../.github/workflows/vulnerability-scan.yml) | "Every pull request generated by Dependabot triggers an automated Trivy vulnerability scanner. The pipeline fails with `exit-code: 1` if any Critical CVE is detected, preventing vulnerable code from ever reaching production." |
| **4. "How do you protect stateful vector databases from breaking changes caused by automated upgrades?"** | [`.github/dependabot.yml`](../../.github/dependabot.yml) | "The Qdrant vector database container is pinned to `qdrant/qdrant:v1.12.x` and explicitly ignored by Dependabot rules under formal exception `EXC-CIS7-QDRANT-01`. Upgrades are gated through manual staging validation." |
| **5. "What is your rollback procedure if an application dependency patch breaks production?"** | [`APPRAISO_APP_PATCH_MANAGEMENT_POLICY.md § 5`](./APPRAISO_APP_PATCH_MANAGEMENT_POLICY.md#5-rollback--disaster-recovery-provisions) | "For Cloud Run microservices, Google Cloud instantly shifts 100% traffic back to the prior immutable revision. For code and packages, Git revert restores the exact pinned commit within minutes." |
