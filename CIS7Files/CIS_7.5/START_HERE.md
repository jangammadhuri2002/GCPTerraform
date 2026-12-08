# CIS Safeguard 7.5: Internal Enterprise Asset Vulnerability Scanning
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 7.5: Perform Automated Vulnerability Scans of Internal Enterprise Assets (IG2)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD), Private VPC Subnets, Internal Compute VMs, Private Cloud SQL, and Artifact Registry.

---

## 🌟 Quick 1-Click Verification Command

### Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies internal vulnerability scanning policies, asset scoping matrix, authenticated engine configurations, Security Command Center posture, and the Qdrant safe-conduct protocol:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.5\scripts\verify_repo_internal_scan_baseline.ps1"
```

---

## 📁 CIS 7.5 Artifacts Directory Map

```text
CIS7Files/CIS_7.5/
├── START_HERE.md                                         # 🌟 Master implementation & auditor walkthrough
├── APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md   # 📜 Formal Policy & SOP (POL-SEC-CIS-7.5)
├── CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv               # 🗺️ Complete internal asset inventory & scanning schedule
├── CIS_7_5_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor compliance proof (100% PASS)
├── Appraiso_CIS_7.5_Internal_Vulnerability_Scans.docx   # 📄 Formal executive Word submission doc
├── Appraiso_CIS_7.5_Internal_Vulnerability_Scans.html   # 🌐 Printable HTML audit report
├── generate_cis7_5_standalone_doc.py                    # 🐍 Python engine generating executive Word & HTML reports
├── scripts/
│   └── verify_repo_internal_scan_baseline.ps1           # 🛠️ Automated compliance audit script
└── terraform/
    └── internal_vulnerability_scanning.tf               # 🏗️ GCP SCC, OS Config & Qdrant protective firewall IaC
```

---

## 🎯 How Automated Internal Vulnerability Scanning Works in Appraiso

```mermaid
flowchart TD
    subgraph "Internal Authenticated Scanning Engines"
        S1["Google Cloud VM Manager<br/>(OS Config Agent on Linux VMs)"]
        S2["Google Container Analysis API<br/>(Artifact Registry Private Images)"]
        S3["Security Command Center (SCC)<br/>(Cloud SQL & Internal Posture)"]
    end

    subgraph "Internal Enterprise Assets (Private VPC)"
        A1["Compute Engine VMs<br/>(Debian 12 Private Instances)"]
        A2["Private Cloud SQL<br/>(PostgreSQL on Private IP)"]
        A3["Artifact Registry<br/>(Private Microservice Images)"]
        A4["🛡️ Qdrant Vector DB<br/>(Private IP / Pinned v1.12.x)"]
    end

    subgraph "Remediation & Alerting Hand-off (CIS 7.2)"
        REM["Remediation Ticketing<br/>(GitHub Issues / SCC Findings)"]
        URG["🚨 72-Hour Critical SLA<br/>(Urgent Alert to Security Lead)"]
    end

    S1 -->|Authenticated Guest OS Scan| A1
    S3 -->|Database Configuration Audit| A2
    S2 -->|Continuous Container Layer Scan| A3
    S1 -.->|SAFE-CONDUCT RULE: Passive Audit Only / No Port Fuzzing| A4

    A1 & A2 & A3 --> REM
    REM --> URG
```

1. **Authenticated Guest OS Assessment (Google VM Manager):**  
   Linux VMs run the official Google Cloud OS Config agent (`osconfig.googleapis.com`). The agent inspects internal system package manifests (`dpkg`) with root privileges directly on the instance, eliminating network blind spots and preventing packet overhead.
2. **Continuous Internal Container Scanning (Google Container Analysis):**  
   Private microservice images in Artifact Registry are automatically scanned upon push and continuously re-scanned whenever new CVE disclosures appear in the public National Vulnerability Database (NVD).
3. **Internal Cloud SQL Database Posture (GCP SCC):**  
   Cloud SQL PostgreSQL instances operate without public IPs (`private_ip_address = true`). Security Command Center performs weekly automated posture checks against CIS Database Benchmarks.
4. **Strict Qdrant Vector DB Safe-Conduct Protocol:**  
   Qdrant houses memory-mapped property embeddings. Active network port fuzzing, volumetric scanning, or intrusive exploit attempts against ports `6333` and `6334` are strictly prohibited. Qdrant is audited via static image release verification (`v1.12.x`), OS Config guest inspection, and internal VPC firewall tagging (`fw-protect-qdrant-internal-node`) under formal exception `EXC-CIS7-QDRANT-01`.
5. **Remediation Integration:**  
   All internal vulnerabilities hand off directly to the Appraiso Remediation Process (`POL-SEC-CIS-7.2`) with a strict **72-hour SLA on Critical CVEs**.

---

## 🧑‍⚖️ How to Answer the Auditor's Core Questions for CIS 7.5

| Auditor Question | Where is the Evidence? | How to Answer |
| :--- | :--- | :--- |
| **1. "Show me your internal vulnerability scanning policy and schedule."** | [`APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md`](./APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md) | "We enforce policy `POL-SEC-CIS-7.5`. Internal assets undergo automated scans on a weekly and continuous basis (exceeding the CIS quarterly requirement) using authenticated cloud-native tools." |
| **2. "Show me your inventory of internal enterprise assets."** | [`CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv`](./CIS_7_5_INTERNAL_SCAN_SCOPE_MATRIX.csv) | "All internal assets (Private Linux VMs, Cloud SQL private IP, Artifact Registry containers, Cloud Run endpoints, private VPCs) are cataloged with designated scanning engines and frequencies." |
| **3. "Are your internal scans authenticated or unauthenticated?"** | [`APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md § 5`](./APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md#5-authenticated-vs-unauthenticated-internal-scanning) | "We use authenticated agent and hypervisor telemetry (OS Config agent, Container Analysis) as our primary standard to inspect package manifests directly, supplemented by unauthenticated VPC boundary audits." |
| **4. "How do you protect stateful in-memory databases like Qdrant from scanner disruptions?"** | [`terraform/internal_vulnerability_scanning.tf`](./terraform/internal_vulnerability_scanning.tf) | "Qdrant is covered under formal safe-conduct rules (`EXC-CIS7-QDRANT-01`). Intrusive port fuzzing is banned, ingress is locked by VPC firewall rules, and security is verified through static release audits." |
| **5. "What happens when an internal vulnerability is discovered?"** | [`APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md § 7`](./APPRAISO_INTERNAL_VULNERABILITY_SCANNING_POLICY.md#7-vulnerability-remediation-integration-sla-hand-off-to-cis-72) | "Findings immediately trigger tickets under our CIS 7.2 Remediation Policy (`POL-SEC-CIS-7.2`), enforcing a 72-hour Critical SLA and notifying the security lead." |
