# MSXI Clarity Guide: Collecting Service Provider Logs (CIS 8.12)
## What Appraiso Needs MSXI to Confirm & Ready-to-Send Questions

**Purpose:**  
Under **CIS Safeguard 8.12 (Collect Service Provider Logs)**, auditors check that you don't have "blind spots" at external cloud, identity, and vendor platforms. Because **MSXI owns the parent Google Cloud Organization and the Corporate Microsoft Entra ID tenant**, Appraiso cannot verify or turn on several provider-level logs without clarity from MSXI.

---

## 1. The 4 Items Requiring Clarity from MSXI (Plain English)

| # | Service Provider | Why We Need Clarity from MSXI | What Happens Once Confirmed |
| :--- | :--- | :--- | :--- |
| **1** | **Microsoft Entra ID** (`ENTRA-01` Dealership & Corporate SSO) | MSXI owns the Entra ID tenant. Appraiso engineers inside GCP cannot access or pull Entra ID sign-in/MFA logs directly. | MSXI confirms Entra ID Sign-In & Audit logs are flowing into LevelBlue USM alongside Appraiso GCP logs. |
| **2** | **GCP Access Transparency** (`access_transparency`) | This feature logs anytime a *Google Cloud employee* accesses your project. It can ONLY be enabled at the **GCP Organization level** (by MSXI Org Admins) and requires Enterprise/Enhanced GCP Support. | Either MSXI confirms it's enabled at the Org level (and routed automatically), or confirms Standard Support tier is active (which we document cleanly for the auditor). |
| **3** | **GitHub Audit Logs** (`WIF-01` CI/CD Repo) | Our Terraform WIF token exchanges (`sts.googleapis.com`) are already captured in GCP. However, GitHub repository events (code pushes, branch rule changes) live in GitHub. | MSXI confirms if LevelBlue will ingest GitHub logs via a LevelBlue AlienApp/connector, or if Appraiso should stream GitHub events to GCS (if GitHub Enterprise is used). |
| **4** | **Identity Platform & Vertex AI** (`identitytoolkit` / `aiplatform`) | Listed in MSXI's own Integration Prerequisites (§5 & §9), these require Data Access logs / API telemetry exported to LevelBlue. | MSXI confirms the contracted LevelBlue monitoring scope covers Identity Platform TOTP MFA and Vertex AI logs. |

---

## 2. Ready-to-Send Message to MSXI / ISC Team

Copy and paste this exact message to email or message your MSXI contact:

```text
Hi MSXI / ISC Team,

As we finalize CIS Control 8.12 (Collect Service Provider Logs) for Appraiso, there are 4 external/organization-level provider logs that sit on the MSXI Organization or Entra ID side. Could you please clarify the following so we can document the exact shared-responsibility boundaries for the auditor?

1. Microsoft Entra ID Sign-In & Audit Logs (ENTRA-01):
   Since MSXI owns the corporate Entra ID tenant handling Appraiso Dealership/Staff SSO, could you confirm that Entra ID Sign-In, MFA, and Audit logs are already connected into your LevelBlue USM platform?

2. GCP Access Transparency (cloudaudit.googleapis.com/access_transparency):
   Access Transparency is configured at the MSXI GCP Organization level and depends on your Google Cloud Support tier (Enterprise/Enhanced). Is Access Transparency currently enabled at the MSXI Organization level so it flows automatically through our sinks?

3. GitHub Repository Audit Logs (WIF-01 / appraisoterraform):
   Our GCP projects automatically log every keyless Workload Identity Federation (WIF) token exchange via sts.googleapis.com. For GitHub-side actions (code pushes, PR merges, secret updates), does MSXI require us to forward GitHub audit logs into LevelBlue (e.g., via a LevelBlue GitHub connector or GCS export), or is GitHub governed separately under MSXI's DevSecOps policy?

4. Identity Platform & Vertex AI Telemetry Confirmation:
   Your prerequisites brief includes Identity Platform (identitytoolkit.googleapis.com for Dealer TOTP MFA) and Vertex AI (DATA_READ/DATA_WRITE). Please confirm LevelBlue has parsers active for both so we can include them in the Appraiso Log Router sink filter.

Thank you! This clarity will allow us to close CIS 8.12 cleanly in our compliance matrix.

Best regards,
Appraiso Engineering Team
```

---

## 3. How MSXI's Answers Map to Our Auditor Evidence

* **If MSXI says "Yes, Entra ID is in LevelBlue":** We mark `ENTRA-01` as **Active — Managed by MSXI SOC** in our audit matrix.
* **If MSXI says "We don't have GCP Enterprise Support for Access Transparency":** That is completely fine under CIS 8.12 (*"Collect service provider logs, **where supported**"*). We simply document `"Not Supported on Current GCP Tier; GCP System Events & Admin Activity 100% Active"`—which passes audit cleanly!
* **If MSXI gives guidance on GitHub:** We either turn on the connector or document the existing STS WIF + GitHub Actions logs.
