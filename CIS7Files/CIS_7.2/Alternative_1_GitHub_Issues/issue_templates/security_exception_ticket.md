---
name: Security Exception & Operational Hold Request (CIS 7.2)
about: Formal request for temporary risk acceptance or operational hold (e.g. Qdrant)
title: "[EXCEPTION]: <Asset / CVE> Operational Hold Request"
labels: ["security", "exception", "status: under-review"]
assignees: ""
---

## 📋 Security Exception Request (CIS Safeguard 7.2 § 5)

| Field | Detail |
| :--- | :--- |
| **Exception Identifier** | `EXC-CIS7-YYYY-XXX` |
| **Asset / Resource Under Exception** | `qdrant-*-vm` / `Cloud SQL` / `Other` |
| **Identified Vulnerability / Risk** | `CVE-XXXX-XXXXX` / `Automated Reboot Exemption` |
| **Business & Technical Justification** | Explain why an immediate patch cannot be deployed without disruption |
| **Requested Exception Duration** | `30 Days` / `60 Days` / `90 Days (Max)` |
| **Expiration Date** | `YYYY-MM-DD` |

---

## 🛡️ Mandatory Compensating Controls
<!-- List the specific security measures preventing exploitation while the patch is held -->
- [ ] 1. Asset is isolated inside private VPC with zero public internet IP exposure.
- [ ] 2. Firewall rules restrict ingress exclusively to authenticated internal microservices.
- [ ] 3. Cloud Armor WAF / IAM policies prevent untrusted ingress.
- [ ] 4. Automated backup / Persistent Disk Snapshot is verified before any manual maintenance.

---

## ✍️ Formal Leadership Approval (Required by Auditor)
* [ ] **Head of Cloud Security:** `[APPROVED / REJECTED]` - Date: `YYYY-MM-DD`
* [ ] **Lead Platform Engineer:** `[APPROVED / REJECTED]` - Date: `YYYY-MM-DD`
* [ ] **Data / Product Owner:** `[APPROVED / REJECTED]` - Date: `YYYY-MM-DD`
