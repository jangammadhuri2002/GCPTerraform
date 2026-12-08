# Appraiso Standard Third-Party Data Protection & Security Addendum (DPA)
**Template Identifier:** `TMP-SEC-CIS-15.4-DPA`  
**Purpose:** Mandatory schedule attached to vendor contracts to legally bind service providers to CIS 15.4 security requirements.

---

## 1. Information Security Commitments
The Service Provider agrees to maintain administrative, technical, and physical safeguards designed to ensure the confidentiality, integrity, and availability of Customer Data in accordance with industry best practices (e.g., ISO/IEC 27001, SOC 2 Type II).

## 2. Security Incident Notification
In the event of a confirmed or reasonably suspected Security Incident impacting Customer Data or systems, Service Provider shall notify Customer without undue delay and in no event later than **twenty-four (24) hours** after becoming aware of the incident, delivering notification to `cloud-security@appraiso.com` and `security@msxi.com`.

## 3. Data Protection & Encryption
Service Provider shall encrypt all Customer Data:
a. **At Rest:** Using industry standard AES-256 encryption.  
b. **In Transit:** Using modern Transport Layer Security (TLS 1.2 or higher).  
Service Provider is expressly prohibited from using Customer Data to train proprietary or public machine learning models without express prior written consent.

## 4. Right to Audit & Compliance Attestation
Service Provider shall provide Customer, upon annual request, with copies of its current SOC 2 Type II report, ISO/IEC 27001 certificate, and an executive summary of its most recent annual third-party penetration test.

## 5. Term, Data Return, and Certified Destruction
Upon termination of the underlying agreement, Service Provider shall allow Customer thirty (30) days to extract Customer Data, after which Service Provider shall securely delete and crypto-shred all Customer Data in its possession and deliver a formal Certificate of Destruction upon request.
