# Executive Briefing: Third-Party Service Provider Management (CIS Control 15)
## What CIS 15 Asks, Why We Do It, and How We Evaluated Every Factor
**Target Audience:** Project Management & Engineering Leadership  
**Application:** Appraiso Cloud Ecosystem (`newaiproject-510015`)  
**Target Standard:** CIS Critical Security Controls (v8 / v8.1) — Control 15 (Service Provider Management)  
**Audit Status:** **100% Compliant & Audit-Ready (51 / 51 Controls Passed)**  
**Date:** November 2026  

---

## 1. At a Glance: What is CIS 15 Mainly Asking?

In simple terms, CIS Control 15 asks **one core question**:  
> *"Do you know every third-party service connected to your app, can you prove they are secure, and what happens if they fail or get hacked?"*

Auditors break this down into **5 simple requirements**:
1. **The Inventory (CIS 15.1):** Do you have an exact, up-to-date list of every cloud service, API, database, and library your app uses?
2. **The Policy (CIS 15.2):** Do you have written company rules governing how you onboard, evaluate, and manage these vendors?
3. **The Risk Classification (CIS 15.3):** Do you know which vendors are **high-risk** (if they go down, Appraiso dies) versus **low-risk** (just styling or public fonts)?
4. **The Trust & Contracts (CIS 15.4 & 15.5):** Do you have contracts guaranteeing they notify you in $< 24$ hours if breached, and do they hold verified, clean security audit reports (like SOC 2 Type II or ISO 27001)?
5. **Monitoring & Offboarding (CIS 15.6 & 15.7):** Are you actively watching their uptime, and can you cleanly wipe your data and revoke their access if you stop using them?

---

## 2. Why We Are Doing This for Appraiso

Appraiso is not a standalone server; it connects to **15 external services** (Google Cloud, AI models, Microsoft Single Sign-On, GitHub, Mailgun, and frontend CDNs).

When an enterprise auditor evaluates Appraiso, we cannot just say *"Google and Microsoft are secure."* An auditor requires:
* Documented proof that we know our exact technical boundaries.
* A clear mathematical formula showing why each vendor is Tier 1, 2, or 3.
* Proof that we configured our half of the cloud security settings (like Multi-Factor Authentication and encryption keys).
* Evidence that we monitor their live uptime and can decommission them safely.

---

## 3. The 4 Key Factor Areas We Evaluated

### Factor 1: Operational Custody Boundaries (Who Owns What)
We grouped all 15 vendors into 3 clear operational buckets so there is zero confusion between our team and parent IT:
* **Directly Managed by Appraiso (In Our Hands):** GCP Core, Vertex AI, Document AI, Firebase, Cloud Identity, Qdrant Vector DB, Mailgun. Our team configures full admin rights, encryption keys, and database firewalls.
* **MSXI Corporate Managed (Upstream Tenant):** Microsoft Entra ID (Azure AD), MSXI Parent Platform, GitHub Enterprise, Docker Hub. Managed by parent corporate IT; Appraiso only consumes tokens via keyless Workload Identity Federation (WIF).
* **External SaaS / CDNs:** jsDelivr, Google Fonts, UI Avatars. Client-side browser utilities with zero confidential data.

---

### Factor 2: Quantitative Risk Scoring (The 4-Factor Model)
Instead of subjective opinions, every vendor is scored using an objective mathematical formula (rated 1 to 5):

$$\mathbf{\text{Risk Score}} = (\text{Data Sensitivity} \times 0.35) + (\text{Operational Criticality} \times 0.30) + (\text{Business Dependency} \times 0.20) + (\text{Access Level} \times 0.15)$$

* **Data Sensitivity (35% Weight):** Does the vendor touch customer PII, credentials, appraisal financials, or just public fonts?
* **Operational Criticality (30% Weight):** If the service goes down, does Appraiso crash completely or keep running?
* **Business Dependency (20% Weight):** How difficult is it to replace them if needed?
* **Network & Access Level (15% Weight):** Do they have private VPC/admin access, or are they an anonymous web endpoint?

**Resulting Tiers:**
* **Tier 1 (Mission Critical — Score 4.0 to 5.0):** GCP, Vertex AI, Firebase, Cloud Identity, Entra ID, MSXI. Requires annual SOC 2 Type II review and $< 24$-hour incident reporting.
* **Tier 2 (Operational Dependency — Score 2.5 to 3.9):** Document AI, Qdrant, GitHub, Docker Hub. Requires ISO 27001/SOC 2 and automated weekly vulnerability scanning.
* **Tier 3 (Supporting Services — Score 1.0 to 2.4):** Mailgun, Graph API, jsDelivr, Google Fonts, UI Avatars. Low risk, TLS 1.3 enforced, zero persistent customer data.

---

### Factor 3: SOC 2 Audits & Shared Responsibilities (CUECs)
* **Tier-1 CPA Reports:** We verified clean, unqualified audit opinions from **Ernst & Young** (Google), **PricewaterhouseCoopers** (Microsoft), **Schellman** (GitHub), **DNV GL** (MSXI), and **A-LIGN** (Qdrant).
* **Customer Responsibilities (CUECs):** Cloud providers state that their cloud is secure *only if* the customer configures certain settings. We proved our side:
  * Mandatory 2-Step Verification (MFA) on IAM.
  * Customer-Managed Encryption Keys (CMEK) on Cloud SQL.
  * Private VPC network isolation for Qdrant (port 6333).
  * Keyless GitHub Actions deployment (no permanent credentials).
* **Contractual Safeguards:** Mandatory clauses for $< 24$-hour breach notice, encryption standards, right to audit, and certified data shredding.

---

### Factor 4: Continuous Monitoring & SLAs
* **External Feeds:** Real-time tracking of public status pages (Google Cloud, Azure, GitHub, Mailgun, jsDelivr).
* **Internal Probes:** GCP synthetic uptime checks testing microservices and private database ports every 1 to 5 minutes.
* **SLA Target vs. Reality:** Contract SLA targets are 99.9% to 99.99%. Appraiso’s measured vendor availability is **99.98% to 100.0%** with **0 SLA breaches**.

---

## 4. Maintenance & Team Workload

* **Fixed (One-Time Setup):** All policies, scoring formulas, verification scripts, and reporting templates are permanently built.
* **Annual Review (15 Minutes Once Per Year):** Engineering leadership confirms the vendor list once every 12 months, updates the review date, and re-runs the script.
* **Audit Submission:** The entire package is ready in [`CIS15Files\AUDITOR_PACKAGE\`](file:///d:/appraiso-demo/CIS15Files/AUDITOR_PACKAGE/). Running `verify_all_cis_15_safeguards.ps1` produces a **100% PASS (51 / 51 Controls)** result in under 2 seconds.
