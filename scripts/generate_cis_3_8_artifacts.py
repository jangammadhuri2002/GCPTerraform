import json
import csv
import os

FLOWS_SPEC = [
    {
        "id": "F01",
        "title": "DEALER BROWSER ACCESS & APP INGRESS",
        "path": "Dealer browser -> Regional LB + Cloud Armor -> Appraiso App",
        "source": "Dealership Users (Dealer Mobile / Tablet Browser)",
        "destination": "Regional HTTPS Load Balancer + Cloud Armor -> Appraiso App (Cloud Run)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443",
        "auth": "Identity Platform token with TOTP MFA; app RBAC claims",
        "encryption_transit": "TLS 1.2+ Enforced (Google-managed Regional LB SSL Certificate)",
        "encryption_rest": "Volatile container memory; no local disk persistence",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Dealership appraisal staff access the web application through a Regional External HTTPS Load Balancer protected by Google Cloud Armor WAF rules (OWASP Core Rule Set, rate limiting, and geofencing). Ingress traffic terminates at the Regional LB, which proxies requests to the Cloud Run serverless container instance over Google's internal network. Session validation is enforced using Identity Platform JWT bearer tokens with Time-based One-Time Password (TOTP) MFA."
    },
    {
        "id": "F02",
        "title": "CORPORATE AUDITOR BROWSER ACCESS & APP INGRESS",
        "path": "Auditor browser -> Regional LB + Cloud Armor -> Appraiso App",
        "source": "MSXI Corporate Auditors (Auditor Workstations / Laptops)",
        "destination": "Regional HTTPS Load Balancer + Cloud Armor -> Appraiso App (Cloud Run)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443",
        "auth": "Microsoft Entra ID token with MSXI Corporate MFA; app RBAC",
        "encryption_transit": "TLS 1.2+ Enforced (Google-managed Regional LB SSL Certificate)",
        "encryption_rest": "Volatile container memory; no local disk persistence",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google & Microsoft",
        "status": "Decided Path",
        "narrative": "MSXI Corporate Auditors access the audit engine via the Regional HTTPS Load Balancer. User identity is authenticated against the MSXI Corporate Microsoft Entra ID tenant with corporate MFA policies. Appraiso backend validates the Entra ID claims (OIDC/OAuth 2.0) and enforces role-based access control (RBAC) permitting auditors to inspect appraisal dossiers, view AI damage findings, and export audit compliance packages."
    },
    {
        "id": "F03",
        "title": "DEALER AUTHENTICATION & TOTP CHALLENGE",
        "path": "Dealer browser -> Identity Platform (sign-in, TOTP)",
        "source": "Dealer Browser",
        "destination": "Google Cloud Identity Platform",
        "data_class": "Secret",
        "protocol_port": "HTTPS 443",
        "auth": "User Password + TOTP Multi-Factor Authentication (MFA)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Google Cloud Identity Platform managed encryption (KMS AES-256)",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Dealers initiate interactive sign-in by submitting username/password credentials directly to Google Cloud Identity Platform over HTTPS. The user is prompted for a TOTP challenge (Google Authenticator / MS Authenticator). Upon successful verification, Identity Platform issues an asymmetric RS256 signed ID token containing dealership tenancy attributes."
    },
    {
        "id": "F04",
        "title": "AUDITOR CORPORATE SSO AUTHENTICATION",
        "path": "Auditor browser -> Microsoft Entra ID (MSXI tenant)",
        "source": "Auditor Browser",
        "destination": "Microsoft Entra ID (MSXI Corporate Tenant)",
        "data_class": "Secret",
        "protocol_port": "HTTPS 443",
        "auth": "MSXI Corporate Entra ID with Conditional Access & Corporate MFA",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Microsoft Entra ID cloud tenant managed encryption",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Microsoft",
        "status": "Decided Path",
        "narrative": "MSXI auditors authenticate against the corporate Microsoft Entra ID directory. Conditional Access policies enforce corporate device compliance and MFA. Entra ID issues an RS256 signed JWT asserting corporate auditor identity, security groups, and OEM program assignments."
    },
    {
        "id": "F05",
        "title": "BACKEND TOKEN VALIDATION & PUBLIC KEYS RETRIEVAL",
        "path": "Appraiso App -> Identity Platform / Entra ID token or key endpoints",
        "source": "Appraiso App (Cloud Run Backend)",
        "destination": "Identity Platform / Microsoft Entra ID JWKS Endpoints",
        "data_class": "Secret",
        "protocol_port": "HTTPS 443",
        "auth": "Public Key Cryptography (JWKS caching) / OAuth Client Credentials (TBD)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "In-memory caching of public JSON Web Key Sets (JWKS)",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google & Microsoft",
        "status": "Open Item (TBD)",
        "narrative": "Appraiso backend queries the Identity Platform and Entra ID `/.well-known/jwks.json` endpoints to fetch public signing keys for signature verification. Decision 1 tracks whether backend token validation uses direct internet egress or Cloud NAT egress through an environment VPC."
    },
    {
        "id": "F06",
        "title": "V4 PRE-SIGNED URL GENERATION (SIGNBLOB)",
        "path": "Appraiso App -> Cloud Storage API (signBlob for signed URL)",
        "source": "Appraiso App (Cloud Run Backend)",
        "destination": "Google Cloud Storage API / IAM Credentials API",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "App Service Account (ADC); keyless signBlob (roles/iam.serviceAccountTokenCreator)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "N/A (Ephemeral signed URL string with 15-minute TTL)",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "When a client requests a media upload slot, the backend requests IAM Credentials API `signBlob` to cryptographically sign a V4 PUT URL targeting the evidence bucket with a maximum 15-minute TTL. Decision 2 tracks whether Private Google Access (PGA) or Private Service Connect (PSC) is utilized for Google API egress."
    },
    {
        "id": "F07",
        "title": "DIRECT EVIDENCE MEDIA UPLOAD (V4 SIGNED PUT)",
        "path": "Dealer Browser -> Evidence Bucket (Direct Upload)",
        "source": "Dealer Browser",
        "destination": "Google Cloud Storage Evidence Bucket (gs://*-evidence-*)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 V4 signed PUT",
        "auth": "V4 Pre-Signed URL (15-min TTL or less); ownership verified prior to issue",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Customer-Managed Encryption Keys (CMEK) AES-256 with 90-day rotation",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Browser streams photographic appraisal evidence (JPEG, PNG, WebP) directly to GCS via HTTP PUT using the pre-signed URL. Traffic flows directly to Google Front End (GFE) without traversing the application container, eliminating backend bandwidth bottlenecks. Uploaded objects are encrypted with CMEK."
    },
    {
        "id": "F08",
        "title": "NODE PROXY UPLOAD PATH FOR MEDIA/VIDEO",
        "path": "Dealer Browser -> Appraiso App -> Evidence Bucket (Node proxy)",
        "source": "Dealer Browser",
        "destination": "Appraiso App -> GCS Evidence Bucket",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443",
        "auth": "User Session Token (App Ingress); App Service Account (GCS Egress)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "CMEK AES-256 in Evidence Bucket",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "Alternative upload path where large media or multipart video recordings are proxied through the Appraiso Node.js container before writing to GCS. Decision 3 tracks the exact file types and MIME constraints that route via the Node proxy rather than direct V4 signed upload."
    },
    {
        "id": "F09",
        "title": "APPRAISO APP TO CLOUD SQL (RELATIONAL DATA & AUDIT)",
        "path": "Appraiso App -> Cloud SQL for SQL Server (Private IP)",
        "source": "Appraiso App (Cloud Run)",
        "destination": "Google Cloud SQL (Microsoft SQL Server Standard - Private IP)",
        "data_class": "Confidential",
        "protocol_port": "SQL Server TDS over TLS (Port 1433 / TBD)",
        "auth": "Least-privilege SQL login credentials retrieved from Secret Manager",
        "encryption_transit": "ENCRYPTED_ONLY (TLS 1.2+ mandatory)",
        "encryption_rest": "Google-Managed Encryption Keys (GMEK) AES-256 + SQL Server TDE",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "Cloud Run app queries Cloud SQL for core relational business entities (users, dealers, appraisals, and audit logs) over a private IP via Serverless VPC Access. Decision 4 tracks whether Cloud Run connects directly via private IP or via Cloud SQL Auth Proxy sidecar/connector."
    },
    {
        "id": "F10",
        "title": "WORK REQUEST DISPATCH TO PUB/SUB",
        "path": "Appraiso App -> Pub/Sub Topic (Work Request, Metadata Only)",
        "source": "Appraiso App (Cloud Run)",
        "destination": "Google Cloud Pub/Sub Topic (work-requests-topic)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "App Service Account (ADC) with roles/pubsub.publisher bound strictly to topic",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Google-managed encryption at rest (KMS AES-256)",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "When appraisal intake is completed, the app publishes an asynchronous execution job message containing appraisal ID, evidence GCS URIs, and OEM parameters. No binary payload is ever included in the message body. Work requests are published over TLS to Google Pub/Sub."
    },
    {
        "id": "F11",
        "title": "PUB/SUB PUSH DELIVERY TO PRIVATE AI WORKER",
        "path": "Pub/Sub Push Subscription -> appraiso-ai-worker (Internal Ingress)",
        "source": "Google Cloud Pub/Sub Push Subscription",
        "destination": "appraiso-ai-worker (Cloud Run Private Ingress)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443",
        "auth": "Push Service Account with audience-bound OIDC token (roles/run.invoker)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Volatile container memory",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Pub/Sub pushes work request messages to `appraiso-ai-worker`. The worker service is configured with ingress = 'internal', rejecting any direct public internet traffic. Pub/Sub authenticates each HTTP POST request using a signed Google OIDC token verified by the Cloud Run runtime."
    },
    {
        "id": "F12",
        "title": "AI WORKER TO CLOUD SQL (FINDINGS PERSISTENCE)",
        "path": "appraiso-ai-worker -> Cloud SQL (Direct VPC Egress)",
        "source": "appraiso-ai-worker (Cloud Run)",
        "destination": "Google Cloud SQL (Microsoft SQL Server - Private IP)",
        "data_class": "Confidential",
        "protocol_port": "SQL Server TDS over TLS (Port 1433)",
        "auth": "Dedicated Worker SQL login credentials retrieved from Secret Manager",
        "encryption_transit": "ENCRYPTED_ONLY (TLS 1.2+ mandatory)",
        "encryption_rest": "GMEK AES-256 + SQL Server TDE",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "After performing AI visual inspection, the worker records vehicle damage coordinates, severity scores, repair hour estimates, and confidence ratings into `dbo.AIAnalysisDetails` in Cloud SQL via Direct VPC Egress over private IP with TLS enforced."
    },
    {
        "id": "F13",
        "title": "AI WORKER TO QDRANT VECTOR CLUSTER (EMBEDDINGS SEARCH)",
        "path": "appraiso-ai-worker -> Qdrant VM (Private IP)",
        "source": "appraiso-ai-worker (Cloud Run)",
        "destination": "Qdrant Vector Database VM (Compute Engine Private IP)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 6333 (Qdrant REST / gRPC)",
        "auth": "Qdrant API Key retrieved from Secret Manager; VPC firewall restricted to worker",
        "encryption_transit": "TLS Enforced",
        "encryption_rest": "Google Persistent Disk Default Encryption (GMEK AES-256); CSEK Decision 11 open",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google (Self-Managed Qdrant on GCE)",
        "status": "Decided Path",
        "narrative": "Strict architecture isolation: only `appraiso-ai-worker` is permitted network ingress to Qdrant. The worker queries and stores 1536-dimensional vehicle damage embeddings for cosine similarity lookups against historical repair records. Decision 11 tracks potential CSEK (Customer-Supplied Encryption Keys) disk encryption."
    },
    {
        "id": "F14",
        "title": "AI WORKER TO VERTEX AI (GEMINI 3.5 FLASH INFERENCE)",
        "path": "appraiso-ai-worker -> Vertex AI Gemini 3.5 Flash",
        "source": "appraiso-ai-worker (Cloud Run)",
        "destination": "Google Vertex AI API (Gemini 3.5 Flash Multimodal Endpoint)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "Worker Service Account (ADC) with least-privilege roles/aiplatform.user",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Stateless Google AI processing; prompts not logged or used for training",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "Worker sends multimodal prompts to Google Vertex AI Gemini 3.5 Flash for automated visual damage detection. Decision 5 tracks the exact embedding model ID configured alongside Gemini 3.5 Flash."
    },
    {
        "id": "F15",
        "title": "VERTEX AI DIRECT EVIDENCE READ (GS:// READ)",
        "path": "Vertex AI -> Evidence Bucket (gs:// read)",
        "source": "Google Vertex AI Service Agent",
        "destination": "Google Cloud Storage Evidence Bucket",
        "data_class": "Confidential",
        "protocol_port": "Google Internal Backbone",
        "auth": "Backend Identity (ADC); roles/storage.objectViewer on Vertex SA",
        "encryption_transit": "Google Internal Infrastructure Encryption",
        "encryption_rest": "CMEK AES-256 in Evidence Bucket",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Vertex AI multimodal vision reads vehicle photographs directly from the evidence bucket using internal Google Cloud authenticated storage paths (`gs://bucket/path`), avoiding round-trip image downloading through the worker container."
    },
    {
        "id": "F16",
        "title": "APPLICATION & WORKER RUNTIME SECRET RETRIEVAL",
        "path": "Appraiso App & Worker -> Secret Manager",
        "source": "Appraiso App & appraiso-ai-worker (Cloud Run)",
        "destination": "Google Cloud Secret Manager API",
        "data_class": "Secret",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "Per-secret roles/secretmanager.secretAccessor bound to named SAs",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Cloud KMS HSM AES-256",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "Services retrieve database passwords, Qdrant API keys, and third-party credentials into volatile memory buffers upon initialization or rotation alerts. Decision 2 tracks PGA vs PSC routing for Secret Manager egress."
    },
    {
        "id": "F17",
        "title": "TRANSACTIONAL EMAIL NOTIFICATION (MAILGUN EGRESS)",
        "path": "Appraiso App -> Mailgun API (Dealership Names, Dates)",
        "source": "Appraiso App (Cloud Run)",
        "destination": "Mailgun API (api.mailgun.net)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443",
        "auth": "Mailgun API Key retrieved from Secret Manager",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Mailgun provider managed storage",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Mailgun",
        "status": "Open Item (TBD)",
        "narrative": "App dispatches automated email notifications (appraisal completion alerts, auditor notifications) to Mailgun containing dealership names, dates, and appraisal reference IDs. Decision 1 tracks Cloud Run outbound path (direct internet vs VPC NAT)."
    },
    {
        "id": "F18",
        "title": "AUDIT REPORT GENERATION & SQL INDEXING",
        "path": "Appraiso App or Worker -> Report Bucket & SQL Index",
        "source": "Appraiso App or appraiso-ai-worker",
        "destination": "GCS Report Bucket (gs://*-reports-*) & Cloud SQL",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API & TDS 1433",
        "auth": "Service Account (ADC) with roles/storage.objectCreator",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "GMEK AES-256; automated Archive storage class transition after 12 months",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "Generates certified appraisal PDF dossiers, stores the document in the dedicated report bucket, and indexes the document URI in Cloud SQL. Decision 6 tracks whether App or Worker possesses primary ownership for report generation."
    },
    {
        "id": "F19",
        "title": "AUTHORIZED REPORT & EVIDENCE DOWNLOAD",
        "path": "Report or Evidence Bucket -> Browser (Download)",
        "source": "Google Cloud Storage (Report or Evidence Bucket)",
        "destination": "Dealer or Auditor Browser",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 V4 signed GET",
        "auth": "Fresh authorization per request; short-lived signed URL (15-min TTL)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "CMEK / GMEK AES-256",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Authorized dealers or MSXI corporate auditors retrieve signed PDF reports or original evidence photos via V4 Pre-Signed GET URLs issued on-demand by the application backend after re-verifying tenancy permissions."
    },
    {
        "id": "F20",
        "title": "DETECTIVE INSPECTION TRIGGER PIPELINE",
        "path": "Evidence Bucket -> Inspection Jobs (Trigger)",
        "source": "Google Cloud Storage Evidence Bucket (Object Finalized)",
        "destination": "Cloud Run Jobs (Inspection Engine)",
        "data_class": "Confidential",
        "protocol_port": "Google Event Delivery (Eventarc / Pub/Sub - TBD)",
        "auth": "Dedicated Inspection Service Account with invoke permissions",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Ephemeral job execution memory",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "When a new evidence file is finalized in GCS, an event triggers detective inspection. Decision 7 tracks the exact trigger mechanism between Google Eventarc or direct Pub/Sub storage notification."
    },
    {
        "id": "F21",
        "title": "FFMPEG VIDEO FRAME EXTRACTION TO TEMP BUCKET",
        "path": "Inspection Job (FFmpeg) -> Temporary Bucket",
        "source": "Cloud Run Inspection Job (FFmpeg Container)",
        "destination": "Google Cloud Storage Temporary Bucket",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "Inspection Service Account with scoped bucket access",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "CMEK AES-256; scheduled automated 24-hour cleanup rule",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Detective inspection extracts candidate video frames from 360-degree walkaround MP4 video files using FFmpeg, writing ephemeral frame JPEGs to a temporary CMEK-encrypted staging bucket with a strict 24-hour TTL purge lifecycle rule."
    },
    {
        "id": "F22",
        "title": "INSPECTION AUDIO TRANSCRIPTION (SPEECH-TO-TEXT)",
        "path": "Inspection Job -> Google Speech-to-Text API",
        "source": "Cloud Run Inspection Job",
        "destination": "Google Cloud Speech-to-Text API",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "Inspection Service Account with roles/speech.client",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Stateless audio processing; data processing location pinned to GCP region",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Inspection job extracts audio tracks from video walkarounds and submits them to Google Speech-to-Text API for transcription to detect spoken notes or warranty disclosures. Data location is strictly pinned to EU/US project region."
    },
    {
        "id": "F23",
        "title": "SENSITIVE DATA PROTECTION (SDP / DLP) SCANNING",
        "path": "Inspection Job -> Sensitive Data Protection API",
        "source": "Cloud Run Inspection Job",
        "destination": "Google Cloud Sensitive Data Protection (DLP API)",
        "data_class": "Confidential",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "Inspection Service Account with roles/dlp.user",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Stateless DLP inspection; findings emitted without storing payload data",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Submits audio transcripts and image metadata to Google Cloud Sensitive Data Protection (DLP) to scan for inadvertent PII disclosures (credit card numbers, driver's licenses, SSNs, personal phone numbers, or passwords)."
    },
    {
        "id": "F24",
        "title": "INSPECTION FINDINGS PERSISTENCE & AUDIT LOGGING",
        "path": "Inspection Job -> Cloud SQL & Cloud Logging",
        "source": "Cloud Run Inspection Job",
        "destination": "Cloud SQL (Inspection Findings) & Cloud Logging (Security Events)",
        "data_class": "Confidential",
        "protocol_port": "SQL Server TDS over TLS & HTTPS 443",
        "auth": "Inspection Service Account with roles/logging.logWriter",
        "encryption_transit": "TLS Enforced (Database ENCRYPTED_ONLY & Google TLS 1.2+)",
        "encryption_rest": "Google-managed disk encryption",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Inspection job writes sanitized compliance findings to Cloud SQL and emits high-severity structured security event logs into Cloud Logging. Crucially, raw sensitive text is excluded from logs; only finding IDs, rules matched, and risk scores are emitted."
    },
    {
        "id": "F25",
        "title": "ORGANIZATION AGGREGATED AUDIT LOG EXPORT",
        "path": "Cloud Logging -> Central Pub/Sub (Org Aggregated Sink)",
        "source": "Google Cloud Logging (Environment Projects npd / qa / prd)",
        "destination": "MSXI Central Security Project Pub/Sub Topic",
        "data_class": "Telemetry",
        "protocol_port": "Google Internal (Log Sink Infrastructure)",
        "auth": "Cloud Logging Sink Writer Identity (Service Account) with roles/pubsub.publisher",
        "encryption_transit": "Google Internal Infrastructure Encryption",
        "encryption_rest": "Google-managed encryption at rest",
        "project_env": "All Environment Projects -> MSXI Central Security Project",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Organization-level log sinks automatically capture Admin Activity, System Event, and Data Access audit logs across all Appraiso projects, exporting them in real-time to a central Pub/Sub topic in the MSXI Central Security Project."
    },
    {
        "id": "F26",
        "title": "LEVELBLUE MSSP / SIEM SENSOR TELEMETRY EGRESS",
        "path": "LevelBlue Sensor VM -> LevelBlue Platform",
        "source": "LevelBlue Sensor VM (MSXI Central Security Project)",
        "destination": "LevelBlue MSSP / SIEM Platform (External Endpoint)",
        "data_class": "Telemetry",
        "protocol_port": "HTTPS 443 Outbound",
        "auth": "Pub/Sub Pull Subscriber Identity; LevelBlue Sensor Mutual TLS / API Token",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "LevelBlue managed encrypted security data lake",
        "project_env": "MSXI Central Security Project -> LevelBlue Cloud",
        "provider": "LevelBlue",
        "status": "Open Item (TBD)",
        "narrative": "A dedicated LevelBlue sensor VM pulls audit log messages from the central Pub/Sub subscription and forwards encrypted telemetry outbound to the LevelBlue MSSP SIEM. Decision 8 tracks NAT and proxy egress details for sensor outbound traffic."
    },
    {
        "id": "F27",
        "title": "MICROSOFT DEFENDER FOR ENDPOINT (MDE) EGRESS",
        "path": "MDE on Qdrant VMs -> Defender Platform -> LevelBlue",
        "source": "Microsoft Defender for Endpoint Agent on Qdrant VMs",
        "destination": "Microsoft Defender Cloud Platform -> LevelBlue MSSP",
        "data_class": "Telemetry",
        "protocol_port": "HTTPS 443 Outbound",
        "auth": "MDE Onboarding Package & Connector Credential",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Microsoft Defender cloud data store",
        "project_env": "DEV, UAT, PROD VPCs -> Microsoft Defender Cloud",
        "provider": "Microsoft & LevelBlue",
        "status": "Open Item (TBD)",
        "narrative": "MDE agent running on Qdrant Compute Engine hosts emits endpoint telemetry, threat detection events, and vulnerability signals outbound to Microsoft Defender. Decision 9 tracks the exact outbound network path from Qdrant VMs (Cloud NAT vs Proxy)."
    },
    {
        "id": "F28",
        "title": "NAMED ADMINISTRATOR IAP SECURE SSH ACCESS",
        "path": "Named Administrator -> Identity-Aware Proxy (IAP) -> Qdrant VM (SSH)",
        "source": "Authorized Named Administrator Workstation",
        "destination": "Identity-Aware Proxy (IAP) TCP Forwarding -> Qdrant VM",
        "data_class": "Secret",
        "protocol_port": "SSH Port 22 encapsulated through IAP TCP Forwarding",
        "auth": "MFA-backed Named Identity, Google OS Login, roles/iap.tunnelResourceAccessor",
        "encryption_transit": "IAP TLS Tunnel + SSH Cryptographic Tunnel",
        "encryption_rest": "N/A (Interactive administration session)",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Zero public IP SSH ingress: Qdrant VMs possess private IPs only. Administrators authenticate via Google Identity with corporate MFA and establish SSH tunnels through Google Identity-Aware Proxy (IAP). OS Login enforces audit logging of all administrative shell sessions."
    },
    {
        "id": "F29",
        "title": "CI/CD DEPLOYMENT PIPELINE & BINARY AUTHORIZATION",
        "path": "Cloud Build -> Artifact Registry -> Cloud Run",
        "source": "Google Cloud Build CI/CD Pipeline",
        "destination": "Google Artifact Registry -> Cloud Run (DEV, UAT, PROD)",
        "data_class": "Build",
        "protocol_port": "HTTPS 443 Google API",
        "auth": "Pipeline Service Account identities; Binary Authorization Attestor (PROD)",
        "encryption_transit": "TLS 1.2+ Enforced",
        "encryption_rest": "Google-managed container registry encryption; signed cryptographic attestations",
        "project_env": "Build Project TBD (DEV, UAT, PROD CI/CD)",
        "provider": "Google",
        "status": "Open Item (TBD)",
        "narrative": "Cloud Build compiles container images, generates Software Bills of Materials (SBOMs), performs vulnerability scanning, and deploys images to Cloud Run. In PROD, Google Binary Authorization enforces cryptographic attestor signatures. Decision 10 tracks build project layout and triggers."
    },
    {
        "id": "F30",
        "title": "PROTECTED DISASTER RECOVERY REPLICATION & STORAGE",
        "path": "Cloud SQL & Qdrant -> Protected Recovery Storage",
        "source": "Google Cloud SQL & Qdrant Compute Engine VM Disks",
        "destination": "Protected Recovery Storage (Multi-Region Backup & Snapshot Vault)",
        "data_class": "Confidential",
        "protocol_port": "Google Internal Replication Pipeline",
        "auth": "Dedicated Backup & Recovery Service Identities (Separate IAM admin boundary)",
        "encryption_transit": "Google Internal Infrastructure Encryption",
        "encryption_rest": "Google-Managed Encryption Keys + CMEK for video snapshot archives",
        "project_env": "DEV (smart-audit-engine-npd), UAT (smart-audit-engine-qa), PROD (smart-audit-engine-prd)",
        "provider": "Google",
        "status": "Decided Path",
        "narrative": "Cloud SQL automated daily backups and Qdrant persistent disk snapshots replicate to protected multi-region disaster recovery storage with segregated IAM permissions, ensuring operational resilience and compliance with CIS 3.4 recovery requirements."
    }
]

OPEN_ITEMS = [
    {
        "num": 1,
        "description": "Backend token validation method (F05) and Cloud Run internet egress path, direct or VPC plus NAT (F05, F17)",
        "flows": "F05, F17",
        "owner": "CE-1 with FSE",
        "status": "Open"
    },
    {
        "num": 2,
        "description": "Private Google Access or Private Service Connect for Google APIs (F06, F16)",
        "flows": "F06, F16",
        "owner": "CE-1",
        "status": "Open"
    },
    {
        "num": 3,
        "description": "File types that use the Node proxy upload path (F08)",
        "flows": "F08",
        "owner": "FSE",
        "status": "Open"
    },
    {
        "num": 4,
        "description": "Cloud SQL connection method, direct or connector, and port (F09)",
        "flows": "F09",
        "owner": "CE-2 with FSE",
        "status": "Open"
    },
    {
        "num": 5,
        "description": "Exact embedding model ID alongside Gemini 3.5 Flash (F14)",
        "flows": "F14",
        "owner": "FSE",
        "status": "Open"
    },
    {
        "num": 6,
        "description": "Which service writes reports, app or worker (F18)",
        "flows": "F18",
        "owner": "FSE",
        "status": "Open"
    },
    {
        "num": 7,
        "description": "Inspection trigger mechanism, for example Eventarc or Pub/Sub notification (F20)",
        "flows": "F20",
        "owner": "CE-3",
        "status": "Open"
    },
    {
        "num": 8,
        "description": "LevelBlue sensor NAT or proxy egress details (F26)",
        "flows": "F26",
        "owner": "MSXI, with CE-3",
        "status": "Open"
    },
    {
        "num": 9,
        "description": "Qdrant VM outbound path for MDE (F27)",
        "flows": "F27",
        "owner": "CE-1",
        "status": "Open"
    },
    {
        "num": 10,
        "description": "Cloud Build project and per-environment triggers (F29)",
        "flows": "F29",
        "owner": "CE-3",
        "status": "Open"
    },
    {
        "num": 11,
        "description": "Qdrant disk CSEK decision, GCP 4.7 (F13)",
        "flows": "F13",
        "owner": "MSXI, with CE-2",
        "status": "Open"
    },
    {
        "num": 12,
        "description": "Final data classes for every flow (all)",
        "flows": "All (F01-F30)",
        "owner": "Data Owner (MSXI)",
        "status": "Provisional"
    }
]

# 1. Generate CSV
csv_headers = [
    "Flow_ID",
    "Full_Flow_Pathway",
    "Source_Component",
    "Destination_Component",
    "Data_Class",
    "Protocol_and_Port",
    "Authentication_Mechanism",
    "Encryption",
    "Project_and_Environment",
    "Service_Provider",
    "Design_Status"
]

csv_rows = []
for f in FLOWS_SPEC:
    csv_rows.append({
        "Flow_ID": f["id"],
        "Full_Flow_Pathway": f["path"],
        "Source_Component": f["source"],
        "Destination_Component": f["destination"],
        "Data_Class": f["data_class"],
        "Protocol_and_Port": f["protocol_port"],
        "Authentication_Mechanism": f["auth"],
        "Encryption": f["encryption_transit"],
        "Project_and_Environment": f["project_env"],
        "Service_Provider": f["provider"],
        "Design_Status": f["status"]
    })

csv_paths = [
    r"d:\appraiso-demo\CIS3Files\CIS_3.8_Data_Flows\CIS_3_DATA_FLOWS_INVENTORY.csv",
    r"d:\appraiso-demo\CIS3Files\CIS_3_DATA_FLOWS_INVENTORY.csv"
]

for cp in csv_paths:
    with open(cp, "w", newline="", encoding="utf-8-sig") as csv_file:
        writer = csv.DictWriter(csv_file, fieldnames=csv_headers)
        writer.writeheader()
        writer.writerows(csv_rows)
    print(f"Wrote CSV to {cp}")

# 2. Update CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt
spec_path = r"d:\appraiso-demo\CIS3Files\CIS_3.8_Data_Flows\CIS_3_DATA_FLOWS_AND_STORAGE_SPECIFICATION.txt"

# Read existing Part A (lines 1 to 232)
with open(spec_path, "r", encoding="utf-8", errors="ignore") as f:
    existing_lines = f.readlines()

part_a_lines = []
for line in existing_lines:
    if "3. PART B: IN-DETAIL NETWORK DATA FLOWS" in line:
        break
    part_a_lines.append(line)

new_content = "".join(part_a_lines)
new_content += """--------------------------------------------------------------------------------
3. PART B: IN-DETAIL NETWORK DATA FLOWS (HOW DATA TRAVELS - TARGET ARCHITECTURE)
--------------------------------------------------------------------------------
Source Authority : Appraiso Data Flows CIS 3.8.pptx (Miracle Software Systems for MSXI)
Date             : 29 October 2026
Scope            : 30 Target-State Flows (F01 to F30) spanning DEV, UAT, and PROD
Associated CSV   : CIS3Files/CIS_3.8_Data_Flows/CIS_3_DATA_FLOWS_INVENTORY.csv
Associated MD    : CIS3Files/CIS_3.8_Data_Flows/CIS_3_TECHNICAL_DATA_INVENTORY.md

"""

for f in FLOWS_SPEC:
    new_content += f"""FLOW {f['id']}: {f['title']}
- Full Pathway           : {f['path']}
- Source Component       : {f['source']}
- Destination Component  : {f['destination']}
- Data Classification    : {f['data_class']}
- Protocol & Port        : {f['protocol_port']}
- Authentication         : {f['auth']}
- Encryption in Transit  : {f['encryption_transit']}
- Encryption at Rest     : {f['encryption_rest']}
- Project & Environment  : {f['project_env']}
- Service Provider       : {f['provider']}
- Design Status          : {f['status']}
- Technical Narrative    : {f['narrative']}

"""

new_content += """--------------------------------------------------------------------------------
4. PART C: TRACKED ARCHITECTURE DECISIONS & GOVERNANCE
--------------------------------------------------------------------------------
The target-state architecture tracks 12 discrete architectural decision items
assigned to named technical owners (Miracle Cloud Engineers CE-1/2/3, Full-Stack 
Engineers FSE, and MSXI Data Owner).

"""

for o in OPEN_ITEMS:
    new_content += f"""ITEM #{o['num']:02d}:
- Decision Required : {o['description']}
- Associated Flows  : {o['flows']}
- Assigned Owner    : {o['owner']}
- Current Status    : {o['status']}

"""

new_content += """--------------------------------------------------------------------------------
5. PART D: ANNUAL REVIEW CYCLE & MATERIAL CHANGE GOVERNANCE
--------------------------------------------------------------------------------
Per CIS Controls v8.1 Safeguard 3.8, data flows must be reviewed annually and
prior to the production deployment of any material architecture changes.

REVIEW LIFECYCLE:
- Current Target Version : 0.1 Target-State Draft (29 October 2026)
- Review Authority       : Miracle Software Systems & MSXI Data Owner
- Validation Phase       : Week 13 Target-State Production Validation
- Target v1.0 Approval   : Validated against deployed DEV, UAT, and PROD configurations
- Next Mandatory Review  : 12 months post-approval (Annual Cadence)

MATERIAL CHANGE TRIGGERS (Mandatory Re-Evaluation & Approval):
1. A new service, cloud provider, or third-party integration is introduced.
2. A new type or category of data is introduced into an existing network flow.
3. A change to authentication protocols (e.g., OIDC, mTLS) or cryptographic algorithms.
4. A new network trust boundary crossing or egress pathway is created.
5. A new environment, cloud project, VPC, or hosting region is provisioned.
6. Closing or formally resolving any of the 12 tracked architecture open items.

================================================================================
END OF SPECIFICATION - APPRAISO-CIS-DATA-INVENTORY-FLOWS-001 (30 TARGET FLOWS)
================================================================================
"""

with open(spec_path, "w", encoding="utf-8") as f:
    f.write(new_content)

print(f"Updated {spec_path} with 30 target flows, 12 decisions, and annual review cycle.")
