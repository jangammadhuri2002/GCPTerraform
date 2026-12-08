# CIS Controls v8.1 — Safeguard 3.8: Document Data Flows
## Target-State Data Flows, Network Pathways & Trust Boundaries

---

### Document Control
- **Document Reference:** `APPRAISO-CIS-3.8-DATA-FLOWS-v1.0`
- **Safeguard Reference:** CIS Controls v8.1 Safeguard 3.8 (Implementation Group 2 & 3)
- **Classification:** MSXI Confidential / Regulatory Architecture Document
- **Source Presentation:** `Appraiso Data Flows CIS 3.8.pptx` (Miracle Software Systems for MSXI)
- **Target Environments:**
  - **DEV:** `smart-audit-engine-npd` (VPC Peering: `10.10.0.0/16`)
  - **UAT / QA:** `smart-audit-engine-qa` (VPC Peering: `10.20.0.0/16`)
  - **PROD:** `smart-audit-engine-prd` (VPC Peering: `10.30.0.0/16`)
- **Version:** 0.1 Target-State Draft | **Date:** 29 October 2026
- **Prepared By:** Miracle Software Systems | **Approver:** Data Owner (MSXI InfoSec)
- **Review Cycle:** Annual Review (Mandatory) + Prior to Material Architecture Changes

---

## 1. Executive Summary & Architecture Scope

CIS Controls v8.1 Safeguard 3.8 establishes:
> *"Document data flows across applications, databases, cloud platforms, and internal/external boundaries. Review annually and upon material architecture changes."*

Appraiso's target-state architecture establishes **30 discrete data flows (F01 through F30)** spanning five architectural domains:
1. **User Access & Sign-In (F01–F06):** Browser ingress through Regional HTTPS Load Balancer, Cloud Armor WAF, Microsoft Entra ID (MSXI Tenant), and Identity Platform.
2. **Media Upload & Transaction Processing (F07–F12):** V4 Pre-Signed GCS uploads (15-min TTL), Node proxy streaming for video, Cloud SQL (Microsoft SQL Server private IP), and Pub/Sub work dispatch.
3. **AI Worker & Knowledge Retrieval (F13–F18):** Strict isolation where **only the private `appraiso-ai-worker`** connects to Qdrant Vector DB (HTTPS 6333) and Google Vertex AI (Gemini 3.5 Flash).
4. **Detective Inspection & Security Pipeline (F19–F24):** Event-triggered Cloud Run inspection jobs running FFmpeg frame extraction, Speech-to-Text, and Sensitive Data Protection (DLP).
5. **Security Telemetry, Admin, CI/CD, and Recovery (F25–F30):** Organizational Cloud Logging sinks, LevelBlue MSSP/SIEM sensor integration, Microsoft Defender for Endpoint (MDE), IAP SSH administration, Cloud Build Binary Authorization, and protected disaster recovery storage.

---

## 2. Visual Architecture Diagrams & Trust Boundaries

### 2.1 Domain 1: Global Context & External Trust Boundaries (Slide 3)

```mermaid
flowchart TD
    subgraph ExternalActors["External Principals & Third Parties"]
        Dealer["Dealership Users\n(Dealer Mobile / Tablet)"]
        Auditor["MSXI Corporate Auditors\n(Workstations)"]
        Entra["Microsoft Entra ID\n(MSXI Corporate Tenant)"]
        Mailgun["Mailgun API\n(Transactional Email Provider)"]
        LevelBlue["LevelBlue MSSP / SIEM\n(Security Operations)"]
    end

    subgraph EnvironmentBoundary["Environment Project Boundary (DEV / UAT / PROD)"]
        LB["Regional HTTPS LB + Cloud Armor\n(WAF Filtering & TLS 1.2+)"]
        App["Appraiso App\n(Cloud Run Web Engine)"]
        Worker["Appraiso AI Worker\n(Cloud Run Private Ingress)"]
        Storage["GCS Evidence & Report Buckets\n(CMEK AES-256)"]
        SQL["Cloud SQL (SQL Server)\n(Private IP / TLS ENCRYPTED_ONLY)"]
        Qdrant["Qdrant Vector Cluster\n(Private VPC / Port 6333)"]
        Secrets["Google Secret Manager\n(10 Discrete Keys / 90d Rotation)"]
    end

    subgraph GoogleAI["Google Cloud Managed AI Services"]
        Vertex["Vertex AI Gemini 3.5 Flash"]
        STT["Speech-to-Text API"]
        SDP["Sensitive Data Protection (Cloud DLP)"]
    end

    subgraph CentralSec["MSXI Central Security Project"]
        CentralPubSub["Central Pub/Sub Topic\n(Org Aggregated Sink)"]
        LBSensor["LevelBlue Sensor VM\n(Pull Subscription)"]
    end

    Dealer -->|F01: HTTPS 443| LB
    Dealer -->|F03: Auth Challenge| App
    Auditor -->|F02: HTTPS 443| LB
    Auditor -->|F04: Corporate SSO| Entra
    LB --> App
    App -->|F09: Private TDS| SQL
    App -->|F10: Work Request| Worker
    Worker -->|F13: HTTPS 6333| Qdrant
    Worker -->|F14: Multimodal Vision| Vertex
    App -->|F17: Dispatch| Mailgun
    Storage -->|F25: Audit Sink| CentralPubSub --> LBSensor -->|F26: Egress| LevelBlue
```

---

### 2.2 Domain 2: User Access, Upload & Application Data Paths (Slide 4)

```mermaid
flowchart LR
    subgraph Users["Users & Identity"]
        DealerUser["Dealer Browser"]
        AuditorUser["Auditor Browser"]
        IdP["Identity Platform / Entra ID"]
    end

    subgraph Ingress["Ingress Perimeter"]
        RegionalLB["Regional HTTPS Load Balancer\n+ Cloud Armor WAF"]
    end

    subgraph ApplicationCore["Core Application Tier"]
        CloudRunApp["Appraiso App\n(Cloud Run Backend)"]
        SecretMgr["Secret Manager\n(F16)"]
    end

    subgraph StorageData["Storage & Persistence"]
        EvidenceGCS["Evidence & Quarantine GCS\n(F06, F07, F08)"]
        CloudSQL["Cloud SQL Server\n(Private IP - F09)"]
        PubSubTopic["Pub/Sub Topic\n(Work Request - F10)"]
        MailgunAPI["Mailgun\n(F17)"]
    end

    DealerUser -->|F01: HTTPS 443| RegionalLB
    AuditorUser -->|F02: HTTPS 443| RegionalLB
    DealerUser -.->|F03: Sign-In| IdP
    AuditorUser -.->|F04: Entra SSO| IdP
    RegionalLB --> CloudRunApp
    CloudRunApp -->|F05: Validate Tokens| IdP
    CloudRunApp -->|F06: signBlob| EvidenceGCS
    DealerUser -->|F07: Direct V4 Signed PUT| EvidenceGCS
    DealerUser -->|F08: Node Proxy Stream (Video)| CloudRunApp --> EvidenceGCS
    CloudRunApp -->|F09: TDS TLS Enforced| CloudSQL
    CloudRunApp -->|F10: Publish Work| PubSubTopic
    CloudRunApp -->|F16: Fetch Credentials| SecretMgr
    CloudRunApp -->|F17: Dispatch Notifications| MailgunAPI
```

---

### 2.3 Domain 3: AI Processing — Worker-Only Access (Slide 5)

```mermaid
flowchart TD
    subgraph WorkDispatch["Work Dispatch Tier"]
        AppPublisher["Appraiso App (Publisher)"]
        Topic["Pub/Sub Work Request Topic\n(No File Payloads)"]
        PushSub["Pub/Sub Push Subscription\n(F11: Audience-Bound OIDC)"]
    end

    subgraph PrivateWorker["Private Compute Perimeter (Internal Ingress Only)"]
        AIWorker["appraiso-ai-worker\n(Cloud Run Worker)"]
    end

    subgraph BackendResources["Private Backends & Model APIs"]
        SQLServer["Cloud SQL Server\n(F12: Direct VPC Egress)"]
        QdrantCluster["Qdrant Vector DB VMs\n(F13: HTTPS 6333 / API Key)"]
        VertexGemini["Vertex AI Gemini 3.5 Flash\n(F14: Regional Endpoint)"]
        EvidenceBucket["Evidence Bucket (CMEK)\n(F15: gs:// Direct Read)"]
        RecoveryStore["Protected Recovery Storage\n(F30: Cold Vault)"]
    end

    AppPublisher -->|F10: Publish Request| Topic --> PushSub --> AIWorker
    AIWorker -->|F12: Read/Write Assessment| SQLServer
    AIWorker -->|F13: Similarity Query| QdrantCluster
    AIWorker -->|F14: Multimodal Prompt| VertexGemini
    VertexGemini -->|F15: Internal gs:// Read| EvidenceBucket
    AIWorker -.->|F30: Backup Sync| RecoveryStore
```

---

### 2.4 Domain 4: Detective Inspection Pipeline & LevelBlue SIEM (Slide 6)

```mermaid
flowchart TD
    subgraph IngestTrigger["Ingest Event"]
        Uploads["Vehicle Media Uploads\n(F07 / F08)"]
        GCS["Evidence Bucket\n(Object Finalized)"]
    end

    subgraph DetectivePipeline["Asynchronous Inspection Jobs (Cloud Run Jobs - F20)"]
        FFmpeg["FFmpeg Frame Extractor\n(Video Sanitization)"]
        TempGCS["Temporary Bucket (CMEK)\n(F21: Scheduled Purge)"]
        Speech["Speech-to-Text API\n(F22: Audio Inspection)"]
        SDP["Sensitive Data Protection\n(F23: PII Profiling)"]
    end

    subgraph LoggingSIEM["Security Intelligence & SIEM"]
        Findings["Cloud SQL / Cloud Logging\n(F24: Finding Alerts)"]
        CentralSink["MSXI Central Project Sink\n(F25: Org Aggregated Log Sink)"]
        LevelBlueMSSP["LevelBlue MSSP Platform\n(F26: Sensor Egress)"]
    end

    Uploads --> GCS -->|F20: Event Trigger| FFmpeg
    FFmpeg -->|F21: Extract Frames| TempGCS
    FFmpeg -->|F22: Transcribe Audio| Speech
    FFmpeg -->|F23: Inspect PII| SDP
    FFmpeg -->|F24: Record Assessment| Findings
    Findings -->|F25: Log Export| CentralSink -->|F26: Threat Sensor| LevelBlueMSSP
```

---

### 2.5 Domain 5: Administration, Security Telemetry & Recovery (Slide 7)

```mermaid
flowchart LR
    subgraph AdminAccess["Administrative Access"]
        AdminUser["Named Administrator\n(MSXI MFA)"]
        IAP["Cloud IAP TCP Forwarding\n(OS Login / SSH 22)"]
    end

    subgraph MonitoredVMs["Virtual Machines & Endpoints"]
        QdrantHost["Qdrant VM Cluster\n(F28: Private Subnet)"]
        MDE["Microsoft Defender (MDE)\n(F27: Sensor Daemon)"]
    end

    subgraph TelemetryPipeline["SOC Telemetry Pipeline"]
        CentralProject["MSXI Central Security Project\n(F25: Central Pub/Sub)"]
        SensorVM["LevelBlue Sensor Pull\n(F26: Subscription)"]
        LevelBluePlatform["LevelBlue SIEM Platform"]
    end

    subgraph CICDPipeline["CI/CD & Delivery"]
        CloudBuild["Google Cloud Build\n(F29: Pipeline SA)"]
        ArtifactReg["Artifact Registry\n(SBOM & Signatures)"]
        BinAuth["Binary Authorization\n(PROD Enforced)"]
        CloudRun["Cloud Run Services\n(DEV -> QA -> PROD)"]
    end

    AdminUser -->|F28: IAP Tunnel| IAP --> QdrantHost
    QdrantHost --> MDE -->|F27: Defender Egress| LevelBluePlatform
    CentralProject --> SensorVM -->|F26: Egress| LevelBluePlatform
    CloudBuild -->|F29: Push Digest| ArtifactReg --> BinAuth --> CloudRun
```

---

## 3. Master 30-Flow Catalog (F01 to F30)

📄 **Authoritative CSV:** [`CIS3Files/CIS_3.8_Data_Flows/CIS_3_DATA_FLOWS_INVENTORY.csv`](file:///d:/appraiso-demo/CIS3Files/CIS_3.8_Data_Flows/CIS_3_DATA_FLOWS_INVENTORY.csv)

| Flow ID | Pathway / Description | Data Class | Protocol & Port | Authentication Mechanism | Encryption Controls | Service Provider | Status |
| :---: | :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **F01** | Dealer browser → regional LB + Cloud Armor → app | Confidential | HTTPS 443 | Identity Platform token with TOTP MFA; app RBAC | TLS 1.2+ (LB cert) | Google | Decided |
| **F02** | Auditor browser → regional LB + Cloud Armor → app | Confidential | HTTPS 443 | Entra ID token with MSXI MFA; app RBAC | TLS 1.2+ | Google | Decided |
| **F03** | Dealer browser → Identity Platform (sign-in, TOTP) | Secret | HTTPS 443 | Password plus TOTP MFA | TLS 1.2+; rest Google-managed | Google | Decided |
| **F04** | Auditor browser → Entra ID (MSXI tenant) | Secret | HTTPS 443 | MSXI Entra ID with MSXI MFA | TLS 1.2+; rest Microsoft-managed | Microsoft | Decided |
| **F05** | App → Identity Platform / Entra ID token or key endpoints | Secret | HTTPS 443 | Token validation endpoint | TLS 1.2+ | Google / MSFT | Open (◆) |
| **F06** | App → Cloud Storage API (signBlob for signed URL) | Confidential | HTTPS 443 | App service account (ADC); keyless signBlob | TLS 1.2+ | Google | Open (◆) |
| **F07** | Browser → evidence bucket (direct upload) | Confidential | HTTPS 443 (PUT) | V4 Signed URL ($\le$ 15 min TTL); ownership check | TLS 1.2+; CMEK, 90d rotation | Google | Decided |
| **F08** | Browser → app → evidence bucket (Node proxy) | Confidential | HTTPS 443 | User session token; app service account | TLS 1.2+; CMEK for video | Google | Open (◆) |
| **F09** | App → Cloud SQL for SQL Server (private IP) | Confidential | TDS over TLS (1433) | Least-privilege SQL login from Secret Manager | `ssl_mode=ENCRYPTED_ONLY` | Google | Open (◆) |
| **F10** | App → Pub/Sub topic (work request, no payload) | Confidential | HTTPS 443 | App service account (Publisher on topic only) | TLS 1.2+; Google-managed | Google | Decided |
| **F11** | Pub/Sub push → appraiso-ai-worker (internal ingress) | Confidential | HTTPS 443 | Push SA with audience-bound OIDC; scoped Invoker | TLS 1.2+ | Google | Decided |
| **F12** | Worker → Cloud SQL (Direct VPC egress) | Confidential | TDS over TLS | Worker SQL login from Secret Manager | `ssl_mode=ENCRYPTED_ONLY` | Google | Decided |
| **F13** | Worker → Qdrant VM (private IP) | Confidential | HTTPS 6333 | Qdrant API key from Secret Manager; firewall | TLS; Persistent Disk AES-256 | Self-managed | Decided |
| **F14** | Worker → Vertex AI Gemini 3.5 Flash | Confidential | HTTPS 443 | Worker SA (ADC), least-privilege Vertex role | TLS 1.2+ | Google | Open (◆) |
| **F15** | Vertex AI → evidence bucket (gs:// read) | Confidential | Google internal | Backend identity (ADC); zero public URL | Google internal; CMEK | Google | Decided |
| **F16** | App and worker → Secret Manager | Secret | HTTPS 443 | Per-secret `roles/secretmanager.secretAccessor` | TLS 1.2+; KMS AES-256 | Google | Open (◆) |
| **F17** | App → Mailgun (dealership names, dates) | Confidential | HTTPS 443 | Mailgun REST API key from Secret Manager | TLS 1.2+; Mailgun-managed | Mailgun | Open (◆) |
| **F18** | App or worker → report bucket and SQL index | Confidential | HTTPS 443 | Service account (ADC) | TLS 1.2+; 12m archive class | Google | Open (◆) |
| **F19** | Report or evidence bucket → browser (download) | Confidential | HTTPS 443 (GET) | Fresh authorization per request; short-lived URL | TLS 1.2+ | Google | Decided |
| **F20** | Evidence bucket → inspection jobs (trigger) | Confidential | Eventarc / Pub/Sub | Dedicated inspection identity | TLS 1.2+ | Google | Open (◆) |
| **F21** | Inspection job (FFmpeg) → temporary bucket | Confidential | HTTPS 443 | Inspection service account | TLS 1.2+; CMEK, auto-purge | Google | Decided |
| **F22** | Inspection job → Speech-to-Text | Confidential | HTTPS 443 | Inspection service account | TLS 1.2+ | Google | Decided |
| **F23** | Inspection job → Sensitive Data Protection | Confidential | HTTPS 443 | Inspection service account | TLS 1.2+ | Google | Decided |
| **F24** | Inspection job → records (SQL) and findings (Logging) | Confidential | TDS / HTTPS 443 | Inspection service account | TLS; Google-managed | Google | Decided |
| **F25** | Cloud Logging → central Pub/Sub (org sink) | Telemetry | Google internal | Sink writer identity (topic-specific Publisher) | Google internal; Google-managed | Google | Decided |
| **F26** | LevelBlue sensor → LevelBlue platform | Telemetry | HTTPS 443 | Subscription Subscriber; LevelBlue credential | TLS 1.2+; LevelBlue-managed | LevelBlue | Open (◆) |
| **F27** | MDE on Qdrant VMs → Defender → LevelBlue | Telemetry | HTTPS 443 | MDE onboarding package; connector credential | TLS 1.2+ | MSFT / LevelBlue | Open (◆) |
| **F28** | Named admin → IAP → Qdrant VM (SSH) | Secret | SSH 22 via IAP | OS Login, MFA-backed named identity | IAP TLS tunnel plus SSH | Google | Decided |
| **F29** | Cloud Build → Artifact Registry → Cloud Run | Build | HTTPS 443 | Pipeline identities; Binary Authorization (PROD) | TLS 1.2+ | Google | Open (◆) |
| **F30** | Cloud SQL and Qdrant → protected recovery storage | Confidential | Google internal | Recovery identities, separate IAM permissions | Google-managed; CMEK for copies| Google | Decided |

---

## 4. Tracked Architecture Open Items (12 Decisions to Validate)

The architecture presentation defines **12 tracked open decisions** requiring engineering sign-off:

| # | Architecture Decision Needed | Impacted Flows | Assigned Engineering Owner | Target Milestone |
| :-: | :--- | :--- | :--- | :--- |
| **1** | Backend token validation method & Cloud Run egress path (Direct vs VPC + Cloud NAT) | `F05`, `F17` | **CE-1 with FSE** | Sprint 14 / Deployment |
| **2** | Private Google Access (PGA) vs Private Service Connect (PSC) for Google APIs | `F06`, `F16` | **CE-1** | Network Baseline |
| **3** | Specific file types that use the Node proxy upload path vs direct signed upload | `F08` | **FSE (Full-Stack Eng)** | App Media Engine |
| **4** | Cloud SQL connection method (direct private IP vs Cloud SQL Auth Proxy connector) | `F09` | **CE-2 with FSE** | Database Sprint |
| **5** | Exact embedding model ID alongside Vertex AI Gemini 3.5 Flash | `F14` | **FSE** | AI Pipeline Refinement |
| **6** | Which service writes final appraisal reports: `appraiso-app` or `appraiso-ai-worker` | `F18` | **FSE** | Report Worker Design |
| **7** | Inspection job trigger mechanism (Eventarc vs Pub/Sub storage notification) | `F20` | **CE-3** | Ingestion Engine |
| **8** | LevelBlue sensor egress details (Cloud NAT vs Proxy egress path) | `F26` | **MSXI with CE-3** | SOC Integration |
| **9** | Qdrant VM outbound telemetry path for Microsoft Defender for Endpoint (MDE) | `F27` | **CE-1** | Host Security |
| **10** | Dedicated Cloud Build project and per-environment CI/CD trigger bindings | `F29` | **CE-3** | DevOps Pipeline |
| **11** | Customer-Supplied Encryption Key (CSEK) evaluation for Qdrant disk (GCP 4.7) | `F13` | **MSXI with CE-2** | InfoSec Review |
| **12** | Formal MSXI approval of final Data Classification taxonomy across all 30 flows | **All Flows** | **Data Owner (MSXI)** | Compliance Sign-Off |

---

## 5. Annual Review Mandate & Material Change Policy

Per CIS Controls v8.1 Safeguard 3.8 and the architecture review record (Slide 14):
1. **Review Frequency:** Formally reviewed **annually (every 12 months)** by the MSXI Data Owner and Lead Cloud Architect.
2. **Material Change Triggers:** The architecture and data flow diagrams **must be immediately reviewed and updated** upon any of the following 6 triggering events:
   - Introduction of a new service, cloud provider, or third-party integration (e.g., new OCR vendor or payment gateway).
   - Introduction of a new type of data into an existing flow (e.g., adding driver license photos to appraisal jobs).
   - Changes to authentication mechanisms or cryptographic cipher policies (e.g., updating TLS minimum version or token signing algorithm).
   - Introduction of a new network trust boundary crossing or internet egress pathway.
   - Provisioning of a new environment, GCP project, or target hosting region.
   - Formal resolution/closure of any of the 12 open architecture items in Section 4.

---
*MSXI Appraiso DevSecOps — Target-State Data Flow Architecture documented and verified for CIS Controls v8.1 Compliance.*
