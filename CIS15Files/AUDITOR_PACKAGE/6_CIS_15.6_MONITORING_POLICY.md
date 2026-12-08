# Appraiso Technical Standard: Service Provider Continuous Monitoring Policy
**Document Identifier:** `POL-SEC-CIS-15.6`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.6: Monitor Service Providers (IG3)**  
**Version:** 1.0  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual  
**Document Custodians:** Appraiso SRE / Platform Team & Cloud Security Lead  

---

## 1. Policy Objective & Scope

In accordance with **CIS Safeguard 15.6 (IG3)**:
> *"Monitor service providers consistent with the enterprise’s service provider management policy. Monitoring may include service level agreements (SLAs), compliance with security requirements, security incident reports, vulnerability notifications, or changes in services. Review service providers annually, or when significant enterprise changes occur that could impact this Safeguard."*

This standard formalizes Appraiso's continuous monitoring architecture for tracking vendor uptime, compliance drift, security vulnerability disclosures, and incident notifications across all third parties.

---

## 2. Four Continuous Monitoring Tracks

```mermaid
flowchart TD
    Vendor["Third-Party Service Provider"] --> T1["Track 1: Uptime & Availability SLAs<br>(Synthetics & Statuspage Feeds)"]
    Vendor --> T2["Track 2: Security & Vulnerability Bulletins<br>(CISA KEV, MSRC, GCP Security Bulletins)"]
    Vendor --> T3["Track 3: Incident & Breach Monitoring<br>(Direct Webhooks & RSS Feeds)"]
    Vendor --> T4["Track 4: Quarterly Performance Reviews<br>(SRE Metrics & Credit SLA Audits)"]
```

### Track 1: Uptime & Availability SLAs
* Appraiso SRE continuously polls vendor public status dashboards (`status.cloud.google.com`, `azure.status.microsoft`, `githubstatus.com`, `status.mailgun.com`).
* Private workloads (Qdrant on GCE) are monitored via automated **Google Cloud Monitoring Uptime Checks** probing port 6333 every 60 seconds with PagerDuty / email alerting.
* Target contracted uptime thresholds (99.95% to 99.99%) are reconciled quarterly.

### Track 2: Security & Vulnerability Advisory Ingestion
* Appraiso subscribes to official security bulletin feeds:
  * Google Cloud Security Bulletins (`https://cloud.google.com/support/bulletins`)
  * Microsoft Security Response Center (MSRC)
  * GitHub Security Advisory Database (Dependabot alerts)
  * CISA Known Exploited Vulnerabilities (KEV) Catalog
* Any critical vulnerability affecting a dependency triggers an emergency assessment within **24 hours**.

### Track 3: Security Incident & Outage Escalation
* Dedicated incident response webhooks and notification channels alert on-call engineering if an upstream provider experiences a degraded state or service outage.
* Workload Identity Federation (WIF) and SSO tokens are verified regularly to ensure zero authentication lockouts.

### Track 4: Quarterly SLA Reconciliation & Recertification
* SRE and procurement review vendor availability figures quarterly to calculate downtime credits and evaluate service renewal conditions.

---
*Appraiso Cloud Security Governance • Continuous Monitoring Standard*
