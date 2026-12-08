# CIS Safeguard 7.6: External Enterprise Asset Vulnerability Scanning
## Appraiso Implementation & Auditor Verification Master Guide

> **Safeguard Scope:** CIS Controls v8 / v8.1 — **Safeguard 7.6: Perform Automated Vulnerability Scans of Externally-Exposed Enterprise Assets (IG2)**  
> **Classification:** Internal Security Operational Standard  
> **Target Environments:** Appraiso Google Cloud Projects (`newaiproject-510015`, NPD, QA, PROD), Cloud Run Public APIs, Cloud Armor WAF, Cloud Storage Boundaries, and External Perimeters.

---

## 🌟 Quick 1-Click Verification Command

### Run Offline Repository Baseline Verification (No GCP Login Needed)
Verifies external vulnerability scanning policies, perimeter scoping matrix, Web Security Scanner APIs, Cloud Armor edge WAF policies, Cloud Storage public lockdown, and Qdrant external exposure denial:
```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS7Files\CIS_7.6\scripts\verify_repo_external_scan_baseline.ps1"
```

---

## 📁 CIS 7.6 Artifacts Directory Map

```text
CIS7Files/CIS_7.6/
├── START_HERE.md                                         # 🌟 Master implementation & auditor walkthrough
├── APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md   # 📜 Formal Policy & SOP (POL-SEC-CIS-7.6)
├── CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv               # 🗺️ Complete external asset scoping & scan schedule
├── CIS_7_6_AUDITOR_EVIDENCE.csv                         # 📊 Generated auditor compliance proof (100% PASS)
├── Appraiso_CIS_7.6_External_Vulnerability_Scans.docx   # 📄 Formal executive Word submission doc
├── Appraiso_CIS_7.6_External_Vulnerability_Scans.html   # 🌐 Printable HTML audit report
├── generate_cis7_6_standalone_doc.py                    # 🐍 Python engine generating executive Word & HTML reports
├── scripts/
│   ├── verify_repo_external_scan_baseline.ps1           # 🛠️ Automated compliance audit script
│   └── audit_cis_7_6_external_perimeter.ps1             # 🌐 Live GCP external perimeter auditor
└── terraform/
    └── external_vulnerability_scanning.tf               # 🏗️ GCP WSS, Cloud Armor WAF & Qdrant drop rule IaC
```

---

## 🎯 How Automated External Vulnerability Scanning Works in Appraiso

```mermaid
flowchart TD
    subgraph "Public Internet & External Threat Actors"
        PUB["External Web Users / Automated Scanners / Attackers"]
    end

    subgraph "Perimeter Defense & WAF"
        ARMOR["Google Cloud Armor WAF<br/>• Default allow web traffic<br/>• Rate-based ban (1000 req/min) on fuzzers"]
    end

    subgraph "Publicly Exposed Assets"
        CR["Cloud Run Public APIs<br/>(HTTPS / TLS 1.3)<br/>Scanned weekly by Web Security Scanner (WSS)"]
        GCS["Cloud Storage Perimeter<br/>(Public Access Prevention = ENFORCED)"]
    end

    subgraph "Internal Assets (100% Isolated from Outside)"
        VMS["Compute Engine VMs<br/>(Zero Public IPs: nat_ip = null)"]
        QD["🛡️ Qdrant Vector DB<br/>(fw-deny-external-qdrant-ingress drops 0.0.0.0/0)"]
    end

    PUB --> ARMOR
    ARMOR --> CR
    PUB -.->|BLOCKED BY PAP| GCS
    PUB -.->|DROPPED AT PERIMETER FIREWALL| QD
    PUB -.->|BLOCKED: NO PUBLIC ROUTE| VMS
```

1. **Google Cloud Web Security Scanner (WSS):**  
   Configured in [`infra/external_vulnerability_scanning.tf`](file:///d:/appraiso-demo/infra/external_vulnerability_scanning.tf). Dynamically crawls public Cloud Run web applications to discover Cross-Site Scripting (XSS), insecure TLS configurations, cleartext credentials, and outdated third-party JavaScript libraries.
2. **Cloud Armor Edge WAF & Rate Limiting:**  
   Security policy `appraiso-edge-security-policy` enforces automated rate-based bans (`deny(429)` for 10 minutes) against automated vulnerability scanners, brute-force bots, and volumetric path fuzzers.
3. **Cloud Storage Public Lockdown:**  
   Enforced in [`infra/storage.tf`](file:///d:/appraiso-demo/infra/storage.tf). All buckets strictly declare `public_access_prevention = "enforced"` and `uniform_bucket_level_access = true`, preventing accidental public data leaks.
4. **Absolute External Denial for Qdrant Vector DB:**  
   High-priority firewall rule `fw-deny-external-qdrant-ingress` explicitly drops all public internet traffic (`0.0.0.0/0`) targeting ports `6333` and `6334`. Qdrant has zero external attack surface.
5. **Remediation SLA Integration:**  
   All external vulnerabilities integrate into the Appraiso Remediation Policy (`POL-SEC-CIS-7.2`) with an expedited **24 to 72-hour Critical SLA** and direct paging alerts.

---

## 🧑‍⚖️ How to Answer the Auditor's Core Questions for CIS 7.6

| Auditor Question | Where is the Evidence? | How to Answer |
| :--- | :--- | :--- |
| **1. "Show me your external vulnerability scanning policy and schedule."** | [`APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md`](./APPRAISO_EXTERNAL_VULNERABILITY_SCANNING_POLICY.md) | "We enforce policy `POL-SEC-CIS-7.6`. Public assets undergo automated weekly and continuous scanning via Google Cloud Web Security Scanner, exceeding the monthly CIS requirement." |
| **2. "Show me your inventory of externally-exposed assets."** | [`CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv`](./CIS_7_6_EXTERNAL_SCAN_SCOPE_MATRIX.csv) | "All external assets (Cloud Run endpoints, Cloud Armor WAF, storage bucket boundaries, and DNS certificates) are mapped with designated scan tools and TLS baselines." |
| **3. "How do you protect public endpoints from automated vulnerability scanners and fuzzers?"** | [`infra/external_vulnerability_scanning.tf`](../../infra/external_vulnerability_scanning.tf) | "We deploy Google Cloud Armor security policy `appraiso-edge-security-policy` which enforces a rate-based ban (`deny(429)`) against automated scanners exceeding 1,000 requests/minute." |
| **4. "How do you ensure stateful databases like Qdrant are not accidentally exposed to the Internet?"** | [`infra/external_vulnerability_scanning.tf`](../../infra/external_vulnerability_scanning.tf) | "We enforce a high-priority edge firewall rule (`fw-deny-external-qdrant-ingress`) dropping all `0.0.0.0/0` traffic to Qdrant ports `6333`/`6334`, and our VMs have zero public IPs assigned." |
| **5. "How do you prevent public data exposure on Cloud Storage buckets?"** | [`infra/storage.tf`](../../infra/storage.tf) | "100% of our buckets have Public Access Prevention (`PAP = enforced`) and Uniform Bucket-Level Access (`UBLA = true`) codified in Terraform." |
