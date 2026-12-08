# Appraiso Enterprise Vulnerability Remediation Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 7.2 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-7.2` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard (Auditor Ready) |
| **Effective Date** | November 16, 2026 |
| **Review Cadence** | **Monthly Review** (per CIS 7.2 mandate) |
| **Document Owner** | Head of Cloud Security & Platform Engineering |
| **Target Scope** | All Appraiso Environments (`newaiproject-510015`, NPD, QA, PROD) |

---

## 1. Purpose & Objective

This policy establishes and maintains Appraiso's formal **Risk-Based Vulnerability Remediation Process** in compliance with **CIS Critical Security Control 7 (Safeguard 7.2 — Establish and Maintain a Remediation Process, IG1)**.

While CIS 7.1 governs identification and scanning, CIS 7.2 governs **timely action, ticket tracking, prioritization, verification, exception handling, and monthly governance reviews**.

---

## 2. Risk-Based Prioritization Methodology

Vulnerabilities are never addressed purely on a first-in, first-out basis. Appraiso applies a multi-factor risk prioritization model:

$$\text{Remediation Priority} = \text{Exploitation Status (CISA KEV)} + \text{Asset Exposure} + \text{Asset Criticality} + \text{CVSS v3.1}$$

1. **Active Exploitation (CISA KEV):** Any vulnerability confirmed active in the wild by the CISA Known Exploited Vulnerabilities catalog automatically elevates to **Priority 1 (Emergency)**.
2. **Asset Exposure:** Public-facing endpoints (Cloud Run API) take precedence over private VPC resources (Cloud SQL, Qdrant).
3. **Asset Criticality:** Core relational database instances (`dbo.DealerUsers`, `dbo.AppraisalJobs`) take precedence over non-critical test buckets.
4. **CVSS v3.1 Base Score:** Critical (`9.0–10.0`), High (`7.0–8.9`), Medium (`4.0–6.9`), Low (`0.1–3.9`).

---

## 3. Mandatory Remediation SLAs & Escalation

| Priority Tier | Criteria | Remediation SLA | Escalation Target |
| :--- | :--- | :---: | :--- |
| **P1 - CRITICAL** | CVSS 9.0–10.0 OR actively listed in **CISA KEV** | **72 Hours** | Pager alert to Head of Security & Platform Lead |
| **P2 - HIGH** | CVSS 7.0–8.9 with remote exploit potential | **14 Calendar Days** | Platform Engineering Lead |
| **P3 - MEDIUM** | CVSS 4.0–6.9 requiring local or elevated access | **30 Calendar Days** | Bi-weekly sprint backlog |
| **P4 - LOW** | CVSS 0.1–3.9 or informational hardening | **90 Calendar Days** | Quarterly maintenance cycle |

---

## 4. Dual-Engine Ticketing & Tracking Architecture

Appraiso operates a **Dual-Engine Model** to avoid reliance on expensive proprietary ticketing tools:

```mermaid
flowchart TD
    subgraph Engine 1: GitHub Issues (Code & Containers)
        E1["Alternative 1: GitHub Issues"]
        E1 --> T1["Cloud Run Dockerfile CVEs"]
        E1 --> T2["Python / Node Package CVEs"]
        E1 --> T3["PR Gatekeeping & Auto-Close"]
    end

    subgraph Engine 2: GCP SCC (Cloud Infrastructure)
        E2["Alternative 2: GCP SCC Native Lifecycle"]
        E2 --> S1["Cloud SQL Patch Levels"]
        E2 --> S2["GCS Storage Posture (PAP/UBLA)"]
        E2 --> S3["Automated 'ACTIVE' -> 'RESOLVED' State"]
    end

    subgraph Central Compliance Register
        R["CIS_7_2_REMEDIATION_TRACKING_MATRIX.csv"]
    end

    Engine 1 --> R
    Engine 2 --> R
```

1. **Alternative 1 (GitHub Issues & Projects):** Tracks code, container base images, and open-source library vulnerabilities. Closed automatically when a Pull Request referencing `Fixes #<ISSUE_ID>` is merged.
2. **Alternative 2 (GCP Security Command Center):** Tracks Cloud SQL patches, GCS posture, and cloud infrastructure misconfigurations. Transitioned from `ACTIVE` to `RESOLVED` automatically by Google Cloud upon successful re-evaluation.

---

## 5. Mandatory Verification & Re-Scanning Prior to Closure

A vulnerability ticket **cannot be marked closed based on verbal assertion**. Closure requires positive verification proof:
* **Container / Code CVEs:** Must pass the automated Trivy scan in CI/CD with `Exit Code 0` before the closing PR can merge.
* **Cloud Infrastructure:** Must register as `RESOLVED` in Google Cloud Security Command Center.
* **Cloud SQL:** Must confirm the maintenance window successfully updated the database engine patch level.

---

## 6. Exception Management & The Qdrant "Hold" Policy

### 6.1 Exception Eligibility
Exceptions may only be granted when:
1. No vendor patch is currently available.
2. Applying the patch would cause critical business disruption or vector memory corruption (e.g. Qdrant live database).

### 6.2 Exception Protocol for Qdrant (`EXC-CIS7-QDRANT-01`)
* **Justification:** Qdrant VM maintains stateful vector memory; uncoordinated automatic reboots cause data corruption.
* **Compensating Controls:** Private VPC subnet only (zero public IP route), port 6333 restricted to internal VPC connector, and snapshot-first backup protocol.
* **Maintenance Runbook:** Persistent Disk Snapshot captured prior to off-peak scheduled patch application.
* **Mute Config:** Formally tracked via GCP SCC Mute Rule `qdrant-stateful-hold`.

---

## 7. Monthly Review Cadence (CIS 7.2 Mandate)

* In strict compliance with CIS Safeguard 7.2 (*"with monthly, or more frequent, reviews"*), the Cloud Security Lead and Platform Engineering Lead conduct a **Monthly Remediation Review**.
* The review evaluates ticket aging, SLA compliance, open exceptions, and re-scan verification records.
* All monthly outcomes are formally logged in [`MONTHLY_REVIEW_RECORD.md`](./MONTHLY_REVIEW_RECORD.md).
