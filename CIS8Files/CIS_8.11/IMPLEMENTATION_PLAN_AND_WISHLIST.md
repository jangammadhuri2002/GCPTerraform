# CIS Safeguard 8.11: Conduct Audit Log Reviews
## Automated Implementation Plan & To-Do Wish List

**Status:** PLANNED / ON WISH LIST (Nothing Executed or Applied Live Yet)  
**Target Standard:** CIS Controls v8.1 — Safeguard 8.11 (IG2)  
**Architecture Approach:** 100% Automated, Zero Manual Weekly Checking  
**Last Updated:** November 12, 2026

---

## Executive Overview

To satisfy **CIS 8.11 ("Conduct Audit Log Reviews")** without requiring engineers to manually read logs every week, this plan automates the entire process across **3 pillars**:

1. **Native Real-Time GCP Log-Based Alerts (Terraform)** — Instant notifications when critical admin/security events happen.
2. **MSXI LevelBlue 24/7 Continuous SIEM + Scheduled Weekly Reports** — Continuous SOC threat monitoring plus automated weekly executive PDF summaries.
3. **Automated GitHub Actions Weekly Compliance Job (via Existing WIF)** — Keyless Monday-morning cron job producing permanent dated compliance artifacts.

---

## Wish List Item 1: Native Real-Time GCP Log-Based Alerts (via Terraform)

**Goal:** Ensure Google Cloud Monitoring immediately alerts your team by email the exact second a high-risk administrative or security change occurs—24/7, with zero custom servers.

### Planned Resources (Terraform Blueprint)
We will add a dedicated Terraform module (either in [`infra/`](file:///d:/appraiso-demo/infra/) or [`CIS8Files/CIS_8.11/terraform/`](file:///d:/appraiso-demo/CIS8Files/CIS_8.11/)) containing:

1. **Email Notification Channel (`google_monitoring_notification_channel`):**
   - Type: `email`
   - Recipients: `[TO BE PROVIDED BY USER]` (e.g., Security Lead email, DevOps distribution list)

2. **5 Real-Time Log-Based Metrics & Alert Policies:**
   | Alert Policy | GCP Log Filter Trigger | Why It Matters |
   | :--- | :--- | :--- |
   | **1. IAM Admin Privilege Escalation** | `protoPayload.methodName="SetIamPolicy"` granting `roles/owner`, `roles/editor`, or `*admin*` | Detects instant backdoor admin access grants |
   | **2. Service Account Key Creation** | `protoPayload.methodName=~"CreateServiceAccountKey"` | Enforces MSXI no-key-file policy (`v5 §2.10`) |
   | **3. Audit Log / Sink Tampering** | `protoPayload.methodName=~"logging\.sinks\.(delete\|update)" OR protoPayload.methodName=~"buckets\.update"` | Detects attempts to blind logging or alter retention |
   | **4. Firewall & Cloud Armor WAF Changes** | `protoPayload.methodName=~"firewalls\.(delete\|patch\|insert)" OR protoPayload.methodName=~"securityPolicies"` | Detects perimeter security weakening |
   | **5. Policy Denied / Auth Failure Spike** | `logName:"cloudaudit.googleapis.com/policy"` | Detects unauthorized cross-project or IAM probing |

3. **APIs Required (Read/Check Before Apply):**
   - `monitoring.googleapis.com` (Cloud Monitoring API)
   - `logging.googleapis.com` (Already in [`infra/logging.tf`](file:///d:/appraiso-demo/infra/logging.tf))

---

## Wish List Item 2: MSXI LevelBlue 24/7 Continuous SIEM + Scheduled Reports

**Goal:** Align Appraiso's log forwarding with MSXI's LevelBlue SOC so 24/7 threat detection is documented and automated weekly proof is delivered straight to your inbox.

### Planned Action Items with MSXI
Add these two concrete questions/requests to our MSXI coordination checklist:

1. **Confirm 24/7 SOC Alerting & Escalation SLA:**
   - Verify which SIEM alarm severities (Critical / High) trigger automated tickets/emails back to Appraiso Engineering, and confirm the SLA response time (e.g., 15 minutes for Critical).
2. **Enable Automated Weekly Scheduled Reports in LevelBlue USM:**
   - Request MSXI LevelBlue admins to schedule a recurring **Weekly Security Summary & Log Review PDF** sent automatically every Monday morning to: `[TO BE PROVIDED BY USER]`.
   - *Auditor Benefit:* Automatically produces a dated weekly third-party SOC review artifact every single week without human intervention.

---

## Wish List Item 3: Automated GitHub Actions Weekly Compliance Job (Using Existing WIF)

**Goal:** Even if LevelBlue handles 24/7 monitoring, generate an automated, tamper-evident weekly Appraiso internal audit summary using your existing keyless **Workload Identity Federation (`google-github-actions/auth@v2`)**.

### Planned Workflow (`.github/workflows/cis_8_11_weekly_audit.yml`)
Mirroring the exact WIF authentication already configured in [`.github/workflows/deploy.yml`](file:///d:/appraiso-demo/.github/workflows/deploy.yml):

* **Trigger Schedule:** `cron: '0 9 * * 1'` (Every Monday at 09:00 UTC) + `workflow_dispatch` (manual test button).
* **Keyless Authentication:** Uses existing repository variables `${{ vars.GCP_WIF_PROVIDER }}` and `${{ vars.GCP_SERVICE_ACCOUNT }}` with `id-token: write` permission (zero JSON keys).
* **Automated Steps:**
  1. Authenticates read-only to the target GCP project (`${{ vars.GCP_PROJECT_ID }}`).
  2. Queries the past 7 days (`-7d`) of high-risk Cloud Audit Logs (IAM changes, key creations, sink edits, firewall edits, policy denials, Cloud Armor blocks).
  3. Generates a dated Markdown + CSV Weekly Review Summary (`CIS_8.11_WEEKLY_REVIEW_<YYYY-MM-DD>.md`).
  4. Uploads the weekly report as a retained GitHub Actions Workflow Artifact (and optionally commits to an `audit-evidence/` folder or emails a notification).
* **Security Note:** Ensure `${{ vars.GCP_SERVICE_ACCOUNT }}` has `roles/logging.viewer` (read-only) for the audit step.

---

## Pre-Implementation Checklist (Inputs Needed Before Execution)

Nothing will be deployed or executed until you confirm these 4 inputs:

| # | Required Input | Your Choice / Value (Fill When Ready) |
| :--- | :--- | :--- |
| **1** | **Email Address(es) for Real-Time GCP Alerts** | *Pending — user will provide* |
| **2** | **Email Address(es) for MSXI Weekly PDF Reports** | *Pending — user will provide* |
| **3** | **Target GCP Project(s) to Enable First** | e.g., `newaiproject-510015` (DEV) first, then NPD/PROD |
| **4** | **Terraform Placement Preference** | Option A: Integrate into main [`infra/`](file:///d:/appraiso-demo/infra/) (auto-applied by `deploy.yml`) <br>Option B: Keep standalone in `CIS8Files/CIS_8.11/terraform/` |

---

## Implementation Execution Order (When You Give the Green Light)

1. **Phase 1:** Receive email addresses & target project confirmation from you.
2. **Phase 2:** Generate Terraform files (`alerts.tf` / `main.tf`), GitHub Actions workflow `.yml`, Policy SOP, Matrix CSV, and Word/HTML compliance docs.
3. **Phase 3:** Run `terraform plan` (read-only preview) and review the exact alert rules before applying.
4. **Phase 4:** Apply alerts, test one notification email, verify the GitHub Actions workflow manually via `workflow_dispatch`, and send the scheduled report request to MSXI.
