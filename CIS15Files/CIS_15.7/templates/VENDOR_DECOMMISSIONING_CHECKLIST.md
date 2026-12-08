# Appraiso Third-Party Service Provider Decommissioning Checklist
**Template Identifier:** `TMP-SEC-CIS-15.7-DECOMM`  
**Purpose:** Mandatory offboarding checklist executed when retiring any third-party service provider or SaaS tool.

---

## 1. Decommissioning Identification
* **Vendor Legal Name:** __________________________________
* **Provider ID:** `SP-____`
* **Assigned Criticality Tier:** [ ] Tier 1  [ ] Tier 2  [ ] Tier 3
* **Target Decommissioning Date:** __________________________________
* **Lead Decommissioning Engineer:** __________________________________
* **Business Approver:** __________________________________

---

## 2. Technical Execution Verification Gates

| Phase | Action Item | Target System / Location | Verified By | Status |
| :--- | :--- | :--- | :--- | :---: |
| **Data Return** | All proprietary Customer Data exported and verified. | GCS Archive Bucket / Cloud SQL | Database Admin | [ ] PASS |
| **Data Deletion** | Written Certificate of Destruction received from vendor. | Vendor Security Legal Team | Legal Counsel | [ ] PASS |
| **IAM Access** | All vendor service accounts & IAM role bindings removed. | Google Cloud IAM (`newaiproject-510015`) | Cloud Security | [ ] PASS |
| **Secrets Purge** | All API keys, tokens, and OAuth secrets destroyed. | Google Secret Manager (`infra/secrets.tf`) | Platform Eng | [ ] PASS |
| **Network Teardown** | VPC peering routes and firewall rules removed. | Google Cloud VPC Network | DevOps Lead | [ ] PASS |
| **Federation Cut** | WIF / SAML / OIDC trust mappings deleted. | Workload Identity Pool / Entra ID | IAM Architect | [ ] PASS |
| **Inventory Update** | Status updated to DECOMMISSIONED in CIS 15.1 register. | `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` | Cloud Security | [ ] PASS |

---

## 3. Executive Sign-Off & Closure

- **Cloud Security Lead Approval:** ___________________________ Date: ____________
- **MSXI Data Governance Approval:** ___________________________ Date: ____________
- **Decommissioning Execution Status:** [ ] COMPLETE & CLOSED
