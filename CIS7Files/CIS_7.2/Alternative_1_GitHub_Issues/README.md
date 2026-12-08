# Alternative 1: GitHub Issues & Projects Remediation Ticketing Engine
## Zero-Cost, Git-Native Vulnerability Tracking for Appraiso (CIS Safeguard 7.2)

This directory implements **Alternative 1: GitHub Issues & Projects** as Appraiso's formal, auditable ticketing system for **Application Code, Container Images, Dockerfiles, and Open-Source Dependencies**.

---

### Why GitHub Issues Fully Satisfies CIS 7.2 Auditors
Auditors do not require proprietary enterprise software like Jira or ServiceNow. CIS Safeguard 7.2 requires a **traceable, risk-based remediation lifecycle**. GitHub Issues provides:

1. **Direct Commit & PR Linking:** A Pull Request can include `Fixes #14: Bumps python:3.11-slim base image to resolve CVE-2026-1234`. When the PR is merged, GitHub automatically closes the issue with an immutable, cryptographically signed commit timestamp.
2. **Standardized Label Taxonomy:** Enables automated sorting, filtering, and SLA enforcement:
   * `severity: critical` (SLA: 72 Hours)
   * `severity: high` (SLA: 14 Days)
   * `severity: medium` (SLA: 30 Days)
   * `status: triaged`, `status: in-remediation`, `status: pending-rescan`, `status: verified-closed`
3. **Automated Ticketing via Dependabot:** Dependabot automatically creates Pull Requests and alerts for library vulnerabilities without human overhead.
4. **Automated Issue Creation from CI/CD:** When Trivy detects an unfixed Critical CVE, GitHub Actions can automatically open a remediation issue.

---

### Issue Lifecycle Workflow

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Developer / Scanner
    participant GH as GitHub Issues
    participant PR as Pull Request & Trivy
    participant Sec as Security Lead

    Dev->>GH: Open Vulnerability Issue (e.g. VULN-2026-001)
    GH-->>Dev: Assign SLA Label (e.g. severity: critical - 72h)
    Dev->>PR: Push Patched Dockerfile ("Fixes #14")
    PR->>PR: Automated Trivy Re-Scan (Verification Gate)
    Note over PR: Trivy Passes (Exit Code 0)
    PR->>GH: PR Merged -> Issue Auto-Closed with Verification Stamp
    Sec->>GH: Monthly Audit Review & Sign-Off
```

---

### Folder Contents
* **[`issue_templates/vulnerability_remediation_ticket.md`](./issue_templates/vulnerability_remediation_ticket.md)**: Markdown template with SLA fields, CVSS score, affected image/file, and verification steps.
* **[`issue_templates/security_exception_ticket.md`](./issue_templates/security_exception_ticket.md)**: Template for requesting an approved hold or exception (e.g. Qdrant).
* **[`workflows/auto_create_vulnerability_issue.yml`](./workflows/auto_create_vulnerability_issue.yml)**: GitHub Actions workflow to auto-open issues on Critical findings.
* **[`scripts/manage_github_remediation_tickets.ps1`](./scripts/manage_github_remediation_tickets.ps1)**: CLI utility to audit and sync GitHub issues to our offline compliance register.
