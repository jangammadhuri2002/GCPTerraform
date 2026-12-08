# Appraiso Enterprise Application Patch Management Policy & SOP
## Standard Operating Procedure (SOP) — CIS Safeguard 7.4 Compliance

| Document Metadata | Value |
| :--- | :--- |
| **Document ID** | `POL-SEC-CIS-7.4` |
| **Version** | `1.0.0` |
| **Classification** | Internal Security Standard (Auditor Ready) |
| **Effective Baseline Date** | November 16, 2026 |
| **Patching Cadence** | **Weekly Automated Schedule** (Mondays 04:00 UTC - Exceeds Monthly Mandate) |
| **Automated Patch Engine** | GitHub Dependabot & Automated CI/CD Container Rebuilds |
| **Document Owner** | Head of Cloud Security & Lead Application Architect |
| **Target Scope** | All Application Stacks, Container Layers, and IaC Providers across Appraiso |

---

## 1. Purpose & Objective

This policy establishes and maintains Appraiso's formal **Automated Application Patch Management Process** in compliance with **CIS Critical Security Control 7 (Safeguard 7.4 — Perform Automated Application Patch Management, IG1)**.

While CIS 7.3 governs the underlying operating system and hypervisor, CIS 7.4 governs **application software, runtime dependencies, third-party libraries, container base images, and infrastructure provider plugins**, ensuring that application-level vulnerabilities are continuously patched without introducing breaking functional changes.

---

## 2. In-Scope Application Assets & Ecosystems

| Application Asset ID | Application Stack | Scope & Manifest | Automated Patch Engine | Schedule & Trigger |
| :--- | :--- | :--- | :--- | :--- |
| **APP-01** | **Python Core Workloads** | `requirements.txt` (`google-cloud-storage`, etc.) | GitHub Dependabot (`pip`) | Weekly: Mondays at 04:00 UTC |
| **APP-02** | **Container Base Images** | `Dockerfile` (`python:3.11-slim` digest) | GitHub Dependabot (`docker`) | Weekly: Mondays at 04:00 UTC |
| **APP-03** | **Terraform IaC Providers** | `infra/` (`hashicorp/google`, `random`) | GitHub Dependabot (`terraform`) | Weekly: Mondays at 04:00 UTC |
| **APP-04** | **CI/CD Workflow Tools** | `.github/workflows/` (Actions plugins) | GitHub Dependabot (`github-actions`) | Weekly: Mondays at 04:00 UTC |
| **APP-05** | **Vector Database Engine** | `qdrant/qdrant` Docker Application | **EXCLUDED FROM AUTO-BUMP** (Pinned Version) | Approved Change Window (Gated Protocol) |

---

## 3. Automated Application Patching Workflow

```mermaid
sequenceDiagram
    autonumber
    participant D as GitHub Dependabot
    participant PR as Pull Request Gatekeeper
    participant T as Trivy Security Scanner
    participant Eng as Lead Engineer
    participant CR as Google Cloud Run

    D->>PR: Open Automated Patch PR (e.g. Bump package >= 2.15.0)
    PR->>T: Trigger Automated Security & Unit Tests
    Note over T: Trivy verifies zero High/Critical CVEs
    T-->>PR: CI Status Checks Pass (Exit Code 0)
    Eng->>PR: Review Release Notes & Merge PR
    PR->>CR: Keyless WIF Pipeline Rebuilds & Deploys Container
```

1. **Automated Weekly Evaluation:** Dependabot evaluates all application manifests against the GitHub Advisory Database and upstream registries every Monday at 04:00 UTC.
2. **Automated Pull Request Generation:** If an updated library or base image is available, Dependabot opens a Pull Request with complete changelogs and vulnerability advisories.
3. **Automated Testing & Security Gate:** The Pull Request triggers the Trivy security scanner ([`.github/workflows/vulnerability-scan.yml`](../../.github/workflows/vulnerability-scan.yml)). The patch is verified before merge.
4. **Automated Deployment:** Once merged to `main`, the CI/CD pipeline compiles the clean container and deploys the new revision to Google Cloud Run.

---

## 4. Smart Version-Pinning & Protection for Qdrant Application

### 4.1 Technical Justification for Qdrant Exemption
The Qdrant vector database is a mission-critical stateful application. Automated bots blindly bumping vector database minor/major versions can cause:
* Unrecoverable schema drift in collection vector configurations.
* Database startup crashes resulting in total AI damage appraisal outage.

### 4.2 Application Patching Protocol for Qdrant
1. **Explicit Version Pinning:** The Qdrant container image must always be pinned to a specific, vetted minor tag (e.g. `qdrant/qdrant:v1.12.1`) and never use `:latest`.
2. **Exclusion from Automated Bumping:** Qdrant is excluded from unattended automated pull requests.
3. **The 3-Step Gated Upgrade Protocol:**
   * Step 1: Capture a verified Google Cloud Persistent Disk Snapshot of the vector storage volume.
   * Step 2: Test the target Qdrant container release in NPD/QA to ensure full collection read/write compatibility.
   * Step 3: Deploy to production during an approved off-peak maintenance window.

---

## 5. Rollback & Emergency Recovery

If an application update causes functional regressions or latency spikes:
* **Cloud Run Services:** Instantaneous traffic shifting to the previous immutable container revision digest in Google Cloud Console.
* **Source Code:** Git revert of the merged Dependabot Pull Request.
* **Qdrant Vector Engine:** Immediate disk rollback from the pre-upgrade Google Cloud disk snapshot.

---

## 6. Formal Leadership Sign-Off

```text
================================================================================
APPRAISO CIS 7.4 APPLICATION PATCH MANAGEMENT APPROVAL
================================================================================
Policy Identifier:     POL-SEC-CIS-7.4 (Version 1.0.0)
Automated Cadence:     Weekly on Mondays at 04:00 AM UTC (Exceeds Monthly Mandate)
Engines Deployed:      GitHub Dependabot (Docker, pip, terraform, github-actions)
Qdrant Protection:     Version-Pinned with Gated Staging Testing
Status:                COMPLIANT & ACTIVELY ENFORCED

Approvals:
  [APPROVED] Head of Cloud Security & Compliance  - Nov 16, 2026
  [APPROVED] Lead Application & Platform Engineer - Nov 16, 2026
  [APPROVED] AI Systems Engineering Lead          - Nov 16, 2026
================================================================================
```
