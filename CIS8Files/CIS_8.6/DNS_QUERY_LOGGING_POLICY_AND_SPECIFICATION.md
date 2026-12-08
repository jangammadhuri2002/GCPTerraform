# CIS Safeguard 8.6: DNS Query Audit Logging Policy & Specification
## Cloud DNS Telemetry, Threat Intelligence Correlation & SIEM Ingestion (IG2)

| Document Metadata | Details |
| :--- | :--- |
| **Control ID** | CIS Safeguard 8.6 |
| **Safeguard Title** | Collect DNS Query Audit Logs |
| **Implementation Group** | IG2 (and IG3) |
| **Target Scope** | Appraiso Workloads: DEV (`newaiproject-510015`), UAT (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`) |
| **Native Cloud Mechanism** | Google Cloud DNS Server Policies (`enableLogging = true`) on VPC Networks |
| **SIEM Telemetry Stream** | Log Router Sink routing `dns.googleapis.com/dns_queries` to LevelBlue Pub/Sub |
| **Version & Date** | 1.0 — November 2026 |

---

## 1. Requirement & Auditor Objective

> **CIS Safeguard 8.6 Requirement:**  
> *"Collect DNS query audit logs on enterprise assets, where supported."*

### Why Auditors Enforce This:
DNS (Domain Name System) is often referred to as the **"Internet's Phonebook"**, but in cybersecurity, it is the **primary covert channel used by cyber adversaries**:
* **Command & Control (C2) Communication:** When malware or compromised code executes inside a VPC, it immediately initiates DNS lookups to locate its external command servers.
* **DNS Tunneling & Data Exfiltration:** Attackers encode stolen vehicle appraisal records or customer PII into DNS query strings (e.g., `exfil-data.attacker-controlled-domain.com`) to bypass traditional perimeter firewalls.
* **Domain Generation Algorithms (DGA):** Advanced persistent threats generate hundreds of pseudo-random domain names daily. Without DNS query logs, DGA activity is completely invisible.

Collecting DNS query audit logs allows the Security Operations Center (MSXI LevelBlue SOC) to cross-reference every domain requested inside Appraiso against real-time global threat intelligence databases (such as **AlienVault OTX - Open Threat Exchange**).

---

## 2. Cloud-Native Architecture: Google Cloud DNS + Log Router + SIEM

Appraiso implements a zero-overhead, cloud-native architecture that requires **no agent installation on individual VMs or containers**:

```
  ┌─────────────────────────────────────────────────────────────┐
  │                 APPRAISO VPC NETWORKS                       │
  │ • dev-vpc (newaiproject-510015)                             │
  │ • npd-vpc (smart-audit-engine-npd)                          │
  │ • prd-vpc (smart-audit-engine-prd)                          │
  └──────────────────────────────┬──────────────────────────────┘
                                 │
                                 ▼ (Enforced via Cloud DNS Server Policy)
  ┌─────────────────────────────────────────────────────────────┐
  │             GOOGLE CLOUD DNS SERVER POLICY                  │
  │               (enableLogging = true)                        │
  │ Captures 100% of internal & external DNS resolution queries │
  └──────────────────────────────┬──────────────────────────────┘
                                 │
                                 ▼ (Natively emitted to Cloud Logging)
  ┌─────────────────────────────────────────────────────────────┐
  │         LOG STREAM: dns.googleapis.com/dns_queries          │
  │ • Domain Name (queryName)       • Query Type (A, AAAA, TXT) │
  │ • Source IP (Client VM/App)     • Response Code (NOERROR)   │
  │ • Resolution Latency            • UTC Timestamp             │
  └──────────────────────────────┬──────────────────────────────┘
                                 │
                                 ▼ (Log Router Sink: 'appraiso-dns-to-siem-sink')
  ┌─────────────────────────────────────────────────────────────┐
  │            CENTRAL SIEM CLOUD PUB/SUB TOPIC                 │
  │       projects/${SIEM_PROJECT}/topics/appraiso-dns-logs     │
  └──────────────────────────────┬──────────────────────────────┘
                                 │
                                 ▼ (Pull Subscription)
  ┌─────────────────────────────────────────────────────────────┐
  │                 MSXI LEVELBLUE SIEM SOC                     │
  │ Correlates queried domains against AlienVault OTX &         │
  │ triggers P1 alerts on C2, DGA, or Phishing lookups          │
  └─────────────────────────────────────────────────────────────┘
```

---

## 3. Detailed DNS Query Log Schema

Every DNS lookup resolved within Appraiso VPCs is automatically serialized into structured JSON:

```json
{
  "timestamp": "2026-11-11T10:15:30.120Z",
  "logName": "projects/newaiproject-510015/logs/dns.googleapis.com%2Fdns_queries",
  "resource": {
    "type": "dns_query",
    "labels": {
      "project_id": "newaiproject-510015",
      "target_name": "appraiso-dev-vpc"
    }
  },
  "jsonPayload": {
    "queryName": "api.ford-oem-integration.com.",
    "queryType": "A",
    "protocol": "udp",
    "responseCode": "NOERROR",
    "sourceIP": "10.128.0.5",
    "sourceVM": "qdrant-dev-vm",
    "serverIP": "169.254.169.254",
    "latency": "0.0012s"
  }
}
```

### Forensic Field Breakdown:
1. **`queryName`:** The exact fully qualified domain name (FQDN) requested.
2. **`queryType`:** DNS record type (`A` for IPv4, `AAAA` for IPv6, `TXT` for verification, `MX` for mail).
3. **`sourceIP` / `sourceVM`:** The private IP and VM identity of the internal asset that made the request.
4. **`responseCode`:** DNS server response code (`NOERROR`, `NXDOMAIN` for non-existent domains used in DGA detection).
5. **`serverIP`:** Internal metadata resolver (`169.254.169.254`).
6. **`timestamp`:** Sub-millisecond synchronized UTC timestamp.

---

## 4. Auditor Defense & Interview Script

When the auditor reviews CIS Safeguard 8.6, use these exact responses:

| Auditor Question | Appraiso Compliance Response |
| :--- | :--- |
| **"Are DNS query logs collected across your cloud environments?"** | *"Yes. We enforce a Cloud DNS Server Policy with `enableLogging = true` bound to all Appraiso VPC networks across DEV, UAT, and PROD."* |
| **"Do you require agents on virtual machines to capture DNS?"** | *"No. DNS logging is enforced at the Google Cloud SDN hypervisor layer. Every packet sent to the metadata DNS resolver is captured out-of-band with zero performance impact."* |
| **"How do you detect malicious domains?"** | *"DNS query logs are streamed via GCP Log Router to a central Pub/Sub topic where MSXI's LevelBlue SIEM ingests them and correlates queried domains against real-time AlienVault OTX threat intelligence feeds."* |
| **"How long are DNS query logs retained?"** | *"DNS logs are stored in GCP Log Buckets and the central SIEM repository for 400 days in compliance with CIS 8.3 and SEC Rule 17a-4."* |

---

## 5. Audit Verification & Testing Procedure

To verify compliance and generate auditor proof:
1. Run the safe, read-only PowerShell verification script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.6\scripts\audit_dns_query_logging.ps1"
   ```
2. The script checks:
   * Presence of active Cloud DNS server policies (`gcloud dns policies list`).
   * Verification of `enableLogging: true` across all target networks.
   * Discovers recent DNS query log samples in `dns.googleapis.com%2Fdns_queries`.
   * Exports official CSV evidence (`CIS_8.6_DNS_LOGGING_EVIDENCE.csv`) and Markdown report (`CIS_8.6_DNS_LOGGING_AUDIT_REPORT.md`).
