# Alternative 2: Google Cloud Security Command Center (SCC) Native Finding Lifecycle
## Cloud-Native Vulnerability & Misconfiguration Tracking for Appraiso (CIS Safeguard 7.2)

This directory implements **Alternative 2: GCP Security Command Center (SCC) Finding Lifecycle** as Appraiso's formal tracking system for **Cloud SQL, Cloud Storage (GCS), IAM, VPC Networks, and Cloud Infrastructure Posture**.

---

### How GCP SCC Serves as a Native Ticketing System
Google Cloud Security Command Center has a built-in state machine that tracks security findings from birth to resolution:

```mermaid
stateDiagram-v2
    [*] --> ACTIVE: Vulnerability / Misconfiguration Detected
    ACTIVE --> MUTED: Formal Exception Approved (e.g. Qdrant Hold)
    ACTIVE --> IN_REMEDIATION: Engineer Assigned / Terraform Drafted
    IN_REMEDIATION --> RESOLVED: Fix Deployed & Verified by GCP Scanner
    MUTED --> RESOLVED: Exception Superseded or Risk Resolved
    RESOLVED --> [*]: Closed & Archived in GCP Audit Logs
```

1. **`ACTIVE` State (Newly Identified Ticket):**  
   Whenever a misconfiguration (e.g., public bucket) or vulnerability (e.g., obsolete Cloud SQL patch) is discovered, SCC automatically generates a finding record with unique Finding ID, discovery timestamp, and CVSS / severity rating.
2. **`MUTED` State (Formal Exception & Risk Acceptance):**  
   For systems under an approved operational hold (such as `qdrant-*-vm`), a **Mute Rule** is configured. Muted findings are not ignored—they are cataloged under the compliance view with documented business justification and review expiration dates.
3. **`RESOLVED` State (Automated Verification & Closure):**  
   A finding **cannot be manually closed by a human typing "resolved"**. SCC automatically re-evaluates the asset. Once Terraform re-applies the fix (or Cloud SQL applies the patch), SCC mathematically verifies the risk is gone and transitions the state to **`RESOLVED`**.

---

### Why Auditors Accept GCP SCC Native Lifecycle
* **Cryptographically Signed Audit Trail:** Google Cloud cryptographically logs every state change in Cloud Audit Logs (`cloudaudit.googleapis.com/activity`).
* **Zero Shelfware:** Eliminates the risk of a developer closing a Jira ticket without actually deploying the fix to GCP.
* **Continuous Rescanning:** Satisfies CIS 7.2's mandate for post-remediation verification without manual re-scan triggers.

---

### Folder Contents
* **[`terraform/scc_mute_rules.tf`](./terraform/scc_mute_rules.tf)**: Terraform template defining the formal SCC Mute Config for the Qdrant operational hold.
* **[`scripts/audit_scc_findings_lifecycle.ps1`](./scripts/audit_scc_findings_lifecycle.ps1)**: Auditor utility to interrogate live SCC findings and export lifecycle metrics.
