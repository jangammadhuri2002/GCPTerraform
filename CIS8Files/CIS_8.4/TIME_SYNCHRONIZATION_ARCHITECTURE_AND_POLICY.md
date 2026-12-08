# CIS Safeguard 8.4: Time Synchronization Architecture & Policy
## Standardizing Time Across Appraiso Enterprise Assets (IG2)

| Document Metadata | Details |
| :--- | :--- |
| **Control ID** | CIS Safeguard 8.4 |
| **Safeguard Title** | Standardize Time Synchronization |
| **Implementation Group** | IG2 (and IG3) |
| **Asset Type** | Enterprise Cloud Assets, Virtual Machines, Databases, and Identity Providers |
| **Target Scope** | Appraiso DEV (`newaiproject-510015`), UAT (`smart-audit-engine-npd`), PROD (`smart-audit-engine-prd`) |
| **Standardized Timezone** | Coordinated Universal Time (UTC) — ISO 8601 Format |

---

## 1. Requirement & Auditor Objective

> **CIS Safeguard 8.4 Requirement:**  
> *"Standardize time synchronization. Configure at least two synchronized time sources across enterprise assets, where supported."*

### Why Auditors Enforce This:
In forensic investigations and threat hunting (e.g. LevelBlue SOC analyzing an attack):
* If a web server, database, and cloud IAM service have unsynchronized clocks (clock drift), correlating log events becomes impossible.
* Kerberos, OpenID Connect (OIDC), and SAML authentication protocols strictly fail if clock skew between the client and identity provider exceeds 5 minutes.
* CIS 8.4 specifically mandates **at least two independent time sources** to ensure continuous synchronization even if one time server suffers an outage.

---

## 2. The 3 Core Pillars of Appraiso Time Governance

```
  ┌─────────────────────────────────────────────────────────────────────────────┐
  │                 THE 3 PILLARS OF APPRAISO TIME SYNCHRONIZATION              │
  ├─────────────────────────────────────────────────────────────────────────────┤
  │                                                                             │
  │  PILLAR 1: DUAL REDUNDANT TIME SOURCES (At Least Two)                       │
  │  • Primary: Google Internal Hypervisor NTP (metadata.google.internal)       │
  │  • Secondary: Google Anycast Stratum 1 Cluster (time.google.com / 1-4)      │
  │                                                                             │
  │  PILLAR 2: UNIVERSAL UTC TIMEZONE ENFORCEMENT                               │
  │  • Every log, container, database, and API across all environments records  │
  │    timestamps exclusively in UTC (ISO 8601: YYYY-MM-DDTHH:MM:SS.sssZ).      │
  │  • Eliminates daylight savings glitches and cross-region timezone errors.   │
  │                                                                             │
  │  PILLAR 3: GOOGLE TRUETIME & LEAP-SMEAR STABILITY                           │
  │  • Eliminates "leap-second crashes" by smearing the leap second linearly    │
  │    across 24 hours (12 hours before and 12 hours after midnight).           │
  │  • Guarantees sub-millisecond precision for distributed database locks.     │
  └─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Component-by-Component Time Synchronization Scenarios

### Scenario A: Google Cloud Native Services (Serverless & PaaS)
* **Assets:** Cloud Storage (`appraiso-evidence`), Cloud Run API (`appraiso-backend-api`), Secret Manager, Vertex AI.
* **Synchronization Mechanism:** Fully managed by Google Cloud hypervisors backed by Google's atomic clock and GPS infrastructure (**Google TrueTime**).
* **Drift:** Guaranteed **< 1 Millisecond** drift SLA.
* **Redundancy:** Google maintains redundant atomic clock clusters across all global regions.

### Scenario B: Managed Database (Cloud SQL Microsoft SQL Server)
* **Assets:** `projects/${PROJECT}/instances/appraiso-${ENV}-db` (`dbo.AppraisalJobs`, `dbo.DealerUsers`).
* **Synchronization Mechanism:** The underlying host OS continuously synchronizes with `metadata.google.internal` (IP: `169.254.169.254`) and secondary Stratum 1 servers.
* **Database Timestamps:** All SQL triggers and stored procedures enforce `GETUTCDATE()` or `SYSUTCDATETIME()`. Local server time configuration is overridden to UTC.

### Scenario C: Compute Engine Virtual Machines (Qdrant Vector DB)
* **Assets:** `qdrant-${ENV}-vm` (Private IP: 6333).
* **Daemon:** Linux systems utilize `chrony` (recommended over legacy `ntpd`) for rapid drift convergence.
* **Configuration (`/etc/chrony/chrony.conf`):**
  ```text
  # Primary: Google Cloud local hypervisor NTP
  server metadata.google.internal prefer iburst
  
  # Secondary / Redundant Sources: Google Public Stratum 1 Anycast
  server time1.google.com iburst
  server time2.google.com iburst
  server time3.google.com iburst
  server time4.google.com iburst
  ```
* **Fallback Behavior:** If `metadata.google.internal` is unreachable, `chrony` automatically falls back to `time1.google.com` to `time4.google.com` seamlessly.

### Scenario D: Enterprise Identity (Microsoft Entra ID / MSXI SSO)
* **Assets:** MSXI Corporate Tenant & OIDC Authentication.
* **Synchronization Mechanism:** Microsoft Entra ID synchronizes directly with Microsoft Stratum 1 atomic time servers (`time.windows.com`).
* **Tolerance:** Enforces a maximum allowable clock skew of **< 5 minutes** for JWT token expiration (`exp`) and not-before (`nbf`) claims.

### Scenario E: LevelBlue SIEM Sensor & SOC Ingestion
* **Assets:** LevelBlue GCP Sensor VM & USM Anywhere Platform.
* **Synchronization Mechanism:** The sensor VM synchronizes with `metadata.google.internal` and external NTP pools over UDP Port 123.
* **Correlation Precision:** Ensures that when LevelBlue correlates a Cloud Armor block with a database query, the log event timestamps match to within **± 50 milliseconds**.

---

## 4. Failure Modes & Redundancy Protocol

| Failure Scenario | Automated Failover Action | Impact on Logging |
| :--- | :--- | :--- |
| **Local Hypervisor NTP (`metadata.google.internal`) Unreachable** | System automatically switches to secondary time servers (`time1.google.com` - `time4.google.com`). | Zero impact. Log timestamps remain accurate to < 5ms. |
| **Internet / External Egress Down** | VM relies on local link `169.254.169.254` (Private Google Access), which requires no internet. | Zero impact. Internal hypervisor time continues serving. |
| **Leap Second Insertion** | Google's NTP server linearly smears the extra second across a 24-hour window (noon to noon). | Zero shock. Servers never repeat a second, preventing race conditions. |

---

## 5. Audit Verification & Testing Procedure

To prove compliance to an external auditor:

1. **Verify Live NTP Synchronization:**
   Run our automated PowerShell script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "d:\appraiso-demo\CIS8Files\CIS_8.4\scripts\audit_time_synchronization.ps1"
   ```
2. **On Linux Compute Instances (`qdrant-${ENV}-vm`):**
   ```bash
   chronyc sources -v
   chronyc tracking
   timedatectl status
   ```
   *Expected Result:* Stratum 2 or 3, Reference: `metadata.google.internal` (Primary) with active backup servers, Offset < 0.050 seconds.
