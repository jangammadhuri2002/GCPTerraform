# CIS 8.3 Master Cheat Sheet & Quickstart Guide
## Zero-Confusion Manual: Elastic Storage & 400-Day Locked Retention

---

## 1. The Big Picture in 30 Seconds (No Jargon)

Under **CIS Safeguard 8.3 (Ensure Adequate Audit Log Storage)**, an auditor wants proof that:
1. Your log storage will **never run out of space** or drop logs during high traffic.
2. An attacker or rogue admin **cannot delete or overwrite logs** to hide their actions.
3. Your logs are kept for **at least 90 days** (in our GCP environment, we keep them for **400 days**!).

---

## 2. Master Cheat Sheet: What is Input? What is Output? Which Script Does What?

| What We Are Doing | What is the INPUT? (Source) | Which SCRIPT handles it? | What is the OUTPUT? (Auditor Deliverable) |
| :--- | :--- | :--- | :--- |
| **Audit Storage & Retention (1-Click)** | Target GCP Project ID (e.g. `newaiproject-510015`) | ⚡ [`audit_log_storage_and_retention.ps1`](./scripts/audit_log_storage_and_retention.ps1) | • `CIS_8.3_STORAGE_RETENTION_EVIDENCE.csv`<br>• `CIS_8.3_STORAGE_AUDIT_REPORT.md` |
| **Architecture Specification** | GCP Serverless Storage Model | 📋 [`STORAGE_CAPACITY_AND_RETENTION_SPECIFICATION.md`](./STORAGE_CAPACITY_AND_RETENTION_SPECIFICATION.md) | Official capacity specification for compliance submission |

---

## 3. How to Run the Storage Audit Script in Your Testing Project

When you are ready to audit storage capacity and bucket retention in your GCP project, run:

```powershell
powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.3\scripts\audit_log_storage_and_retention.ps1" -ProjectId "newaiproject-510015"
```

* It is **100% read-only**.
* It queries bucket retention and locked status, proving that **`_Required` is locked at 400 days** and generating the CSV & Markdown proof for auditors.
