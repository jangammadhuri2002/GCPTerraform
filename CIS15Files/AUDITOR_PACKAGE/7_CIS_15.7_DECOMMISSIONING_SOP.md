# Appraiso Technical Standard Operating Procedure: Service Provider Decommissioning
**Document Identifier:** `SOP-SEC-CIS-15.7`  
**CIS Control Mapping:** CIS Controls v8 / v8.1 — **Safeguard 15.7: Securely Decommission Service Providers (IG3)**  
**Version:** 1.0  
**Effective Date:** November 17, 2026  
**Review Cadence:** Annual  
**Document Custodians:** Appraiso Cloud Security Lead & Database Administrator  

---

## 1. Objective & Scope

In accordance with **CIS Safeguard 15.7 (IG3)**:
> *"Securely decommission service providers. Decommissioning procedures may include revoking physical and logical access, ensuring secure data return or destruction, and updating the service provider inventory."*

This standard establishes mandatory procedures to cleanly and securely offboard third-party service providers, guaranteeing that zero lingering access, residual credentials, or orphaned data remain in vendor systems upon contract termination.

---

## 2. Decommissioning Workflow & Execution Gates

```mermaid
flowchart TD
    Trigger["Decommissioning Trigger<br>(Sunset / Contract Expiry / Security Event)"] --> Step1["Phase 1: Pre-Decommission Assessment<br>& Data Inventory Mapping"]
    Step1 --> Step2["Phase 2: Secure Data Extraction & Return<br>(Export to GCS Evidence Bucket)"]
    Step2 --> Step3["Phase 3: Cryptographic Erasure & Destruction<br>(Vendor Certificate of Destruction)"]
    Step3 --> Step4["Phase 4: Complete Logical Access Revocation<br>(IAM, WIF, Secret Manager, VPC Peering)"]
    Step4 --> Step5["Phase 5: Master Inventory Update<br>(Record in CIS 15.1 & CIS 15.7 Logs)"]
```

### Phase 1: Pre-Decommission Assessment & Planning
* The Cloud Security Lead, MSXI Data Governance Officer, and Technical Custodian review all active integrations, data flows, and stored artifacts associated with the departing vendor.
* A written Decommissioning Plan is established, defining timeline, extraction targets, and fallback rollback checkpoints.

### Phase 2: Secure Data Return & Archival
* All Appraiso proprietary data, appraisal records, vehicle photos, or logs stored by the vendor are exported via secure HTTPS/TLS 1.3 endpoints.
* Extracted data is ingested into immutable Google Cloud Storage archive buckets (`smart-audit-report-*`) and verified using SHA-256 checksums.

### Phase 3: Certified Data Sanitization & Crypto-Shredding
* The vendor must execute cryptographic erasure or NIST SP 800-88 Rev. 1 media sanitization across all primary databases, backups, and staging caches.
* The vendor must furnish a formal **Certificate of Destruction** signed by an authorized security officer within 30 days.

### Phase 4: Complete Logical Access Revocation
Appraiso engineers execute technical revocation in target environments:
1. **Google Cloud IAM:** Remove all project IAM role bindings, service accounts, and external identity mappings associated with the vendor:
   ```bash
   gcloud projects remove-iam-policy-binding newaiproject-510015 --member="serviceAccount:<VENDOR_SA>" --role="<ROLE>"
   ```
2. **Workload Identity Federation (WIF):** Delete any federated OIDC/SAML provider mappings in `appraiso-msxi-wif`.
3. **Google Secret Manager:** Immediately destroy all active versions of API keys, client secrets, and bearer tokens:
   ```bash
   gcloud secrets versions destroy <VERSION> --secret=<SECRET_NAME> --project=newaiproject-510015
   ```
4. **Network & VPC Firewalls:** Terminate VPC peering, Private Service Access routes, and Cloud Armor allowlist IP entries.
5. **Firebase & Identity Platform:** Remove vendor client domains from authorized OAuth redirect URIs.

### Phase 5: Master Inventory Archival
* Update the vendor's record in `CIS_15_1_SERVICE_PROVIDER_INVENTORY.csv` to `DECOMMISSIONED`.
* Record the completion timestamp and sign-off in `CIS_15_7_DECOMMISSIONING_EXECUTION_LOG.csv`.

---
*Appraiso Cloud Security Governance • Secure Decommissioning Standard*
