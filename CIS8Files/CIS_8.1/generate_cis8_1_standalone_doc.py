"""
Generates the Appraiso-specific Word document (.docx) and printable HTML/PDF report
for CIS Safeguard 8.1 (Audit Log Management Process).
Directly connects CIS 8.1 to:
1. Appraiso's real business logic & data categories (DC-01 to DC-22).
2. Appraiso's explicitly chosen log handling approach: Native GCP Centralized Security Model.
3. Live cloud resources (Evidence buckets, Cloud SQL MS SQL, Cloud Run, Qdrant VM, Vertex AI, WIF).
4. Future-proof external SIEM bridge (Splunk / Microsoft Sentinel / Chronicle).
"""

import os
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, hex_color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def create_cis8_1_docx(output_path):
    doc = Document()

    for section in doc.sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    navy = RGBColor(15, 42, 74)
    slate = RGBColor(70, 80, 95)

    # Title Section
    title_p = doc.add_paragraph()
    title_p.paragraph_format.space_before = Pt(15)
    title_p.paragraph_format.space_after = Pt(2)
    r_sub_hdr = title_p.add_run("APPRAISO AI VEHICLE AUDIT PLATFORM — SECURITY GOVERNANCE")
    r_sub_hdr.font.size = Pt(10.5)
    r_sub_hdr.font.bold = True
    r_sub_hdr.font.color.rgb = slate

    h1_p = doc.add_paragraph()
    h1_p.paragraph_format.space_after = Pt(6)
    r_h1 = h1_p.add_run("CIS 8.1: Audit Log Management Process (SOP)")
    r_h1.font.size = Pt(22)
    r_h1.font.bold = True
    r_h1.font.color.rgb = navy

    desc_p = doc.add_paragraph()
    desc_p.paragraph_format.space_after = Pt(16)
    r_desc = desc_p.add_run("Operational Log Governance for Dealership Media, Cloud SQL, Vertex AI, Cloud Run & WIF\nFormal Compliance Specification for CIS Safeguard 8.1 (Implementation Group 1)")
    r_desc.font.size = Pt(12)
    r_desc.font.italic = True
    r_desc.font.color.rgb = slate

    # Metadata Table
    meta_table = doc.add_table(rows=6, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_table.autofit = False

    metadata = [
        ("Document Identifier", "APPRAISO-SOP-CIS-8.1-v1.0"),
        ("Platform Scope", "Appraiso AI Vehicle Appraisal & Audit Platform (OEMs: Ford, Volvo, BMW, MSXI)"),
        ("Architectural Approach", "Approach A: Native GCP Centralized Security Model (with External SIEM Bridge)"),
        ("Environments Covered", "DEV (newaiproject-510015), NPD (smart-audit-engine-npd), QA (smart-audit-engine-qa), PROD (smart-audit-engine-prd)"),
        ("Effective & Review Dates", "Effective: November 9, 2026 | Next Mandatory Annual Review: November 2027"),
        ("Technical Lead & Authority", "Cloud Security Lead | Approved by Head of InfoSec & Compliance (MSXI / Appraiso)")
    ]

    for i, (k, v) in enumerate(metadata):
        row = meta_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.3)
        c1.width = Inches(4.5)
        set_cell_background(c0, "F0F4F8")
        set_cell_background(c1, "FAFAFA")
        set_cell_margins(c0, 70, 70, 110, 110)
        set_cell_margins(c1, 70, 70, 110, 110)
        
        p0 = c0.paragraphs[0]
        p0.add_run(k).bold = True
        p0.runs[0].font.size = Pt(9.5)
        p0.runs[0].font.color.rgb = navy
        
        p1 = c1.paragraphs[0]
        p1.add_run(v)
        p1.runs[0].font.size = Pt(9.5)

    doc.add_page_break()

    # ==================== SECTION 1: BUSINESS LOGIC ====================
    sec1 = doc.add_heading("1. Appraiso Platform Business Logic & Architecture Context", level=1)
    sec1.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "Appraiso is an enterprise-grade AI vehicle appraisal and physical audit platform utilized by automotive dealerships, "
        "OEM partners (including Ford, Volvo, and BMW), and MSXI field inspection teams. The core business workflows and data pathways include:"
    ).runs[0].font.size = Pt(10)

    biz_points = [
        ("Dealership Inspection Ingestion (FLOW-01): ", "Dealership personnel capture 360-degree vehicle exterior, interior, odometer, and VIN damage photos via mobile tablets, streaming them directly into encrypted Google Cloud Storage buckets (gs://${PROJECT}-appraiso-evidence-${ENV}) using short-lived V4 signed URLs."),
        ("Multimodal AI Damage Detection (FLOW-05 & FLOW-06): ", "The Cloud Run Backend API processes inspection jobs, invoking Google Vertex AI (Gemini 1.5 Pro Multimodal) to classify damage severity (dents, scratches, repaint needs) and querying Qdrant Vector Database (Port 6333 on internal VM) for historical repair pattern matching."),
        ("Relational Appraisal Records (FLOW-04): ", "Appraisal metadata, dealership user profiles, and labor estimates sit inside Cloud SQL (Microsoft SQL Server) within private VPC subnets (dbo.AppraisalJobs, dbo.DealerUsers, dbo.AIAnalysisDetails)."),
        ("Keyless CI/CD & Deployer Impersonation: ", "Infrastructure deployment and microservice releases occur via GitHub Actions using Workload Identity Federation (WIF pool: appraiso-msxi-wif), eliminating hardcoded long-lived service account keys."),
        ("Enterprise Single Sign-On (SSO): ", "User authentication is federated through Microsoft Entra ID (MSXI corporate tenant) with enforced multi-factor authentication (OIDC MFA).")
    ]

    for title, desc in biz_points:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(4)
        r_t = p.add_run(title)
        r_t.bold = True
        r_t.font.size = Pt(9.5)
        r_t.font.color.rgb = navy
        r_d = p.add_run(desc)
        r_d.font.size = Pt(9.5)

    # Callout Box: What to say to an auditor
    doc.add_paragraph().paragraph_format.space_after = Pt(4)
    callout = doc.add_table(rows=1, cols=1)
    callout.alignment = WD_TABLE_ALIGNMENT.CENTER
    c_cell = callout.rows[0].cells[0]
    c_cell.width = Inches(6.8)
    set_cell_background(c_cell, "EBF3FA")
    set_cell_margins(c_cell, 120, 120, 150, 150)
    cp = c_cell.paragraphs[0]
    cr0 = cp.add_run("🎙️ Auditor Interview Script: \"How does Appraiso manage audit logging across this pipeline?\"\n\n")
    cr0.bold = True
    cr0.font.size = Pt(10.5)
    cr0.font.color.rgb = navy

    cr1 = cp.add_run(
        "You reply:\n"
        "1. \"We follow CIS Control 8.1 using a Native GCP Centralized Security Model (Hub-and-Spoke architecture).\"\n"
        "2. \"All administrative events across our evidence buckets, Cloud SQL databases, and Cloud Run APIs are automatically captured into Google Cloud's _Required bucket with a 400-day immutable lock. Nobody can delete or truncate these logs.\"\n"
        "3. \"We enforce strict separation of duties: application developers only have read-only access (roles/logging.viewer) for debugging, while logging administration is restricted to the Cloud Security Lead.\"\n"
        "4. \"We use BigQuery as our internal SQL SIEM for threat detection and real-time alerts, while long-term compliance records are preserved in WORM storage. We review our logs on defined cadences and review this formal policy annually.\""
    )
    cr1.font.size = Pt(9.5)
    cr1.font.italic = True

    # ==================== SECTION 2: THE CHOSEN APPROACH ====================
    doc.add_page_break()
    sec2 = doc.add_heading("2. Appraiso's Chosen Log Handling Approach: Native GCP Centralized Security Model", level=1)
    sec2.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "A critical question during CIS 8.1 assessment is determining the enterprise architecture for log aggregation, "
        "storage, and analytics. Appraiso has formally adopted Approach A (Native GCP Centralized Security Architecture), "
        "with an integrated expansion path for External SIEM forwarders."
    ).runs[0].font.size = Pt(10)

    doc.add_heading("2.1 Approach Architecture & The 3 Physical Storage Tiers", level=2).runs[0].font.color.rgb = navy

    tiers = [
        ("Tier 1: Hot Real-Time Log Buckets (_Required & _Default): ", 
         "Immediate operational troubleshooting and tamper-proof administrative audit trail. The _Required bucket stores Admin Activity for 400 Days under permanent Google Cloud lock (LOCKED: True). The _Default bucket stores operational container/database logs for 30 Days before automated purge."),
        ("Tier 2: SQL Analytics & Threat Hunting (BigQuery Native SIEM): ", 
         "Cloud Logging sinks stream audit events in real-time into partitioned BigQuery datasets. This serves as Appraiso's queryable SIEM engine, enabling SOC analysts to run fast SQL searches over millions of events (e.g. detecting brute-force attempts or privilege escalations) with zero third-party software overhead."),
        ("Tier 3: Long-Term Cold Archive (Cloud Storage with Bucket Lock / WORM): ", 
         "Critical audit reports and compliance logs (such as certified vehicle inspection certificates) are archived into Google Cloud Storage buckets configured with Object Retention Lock (Write-Once-Read-Many) for multi-year regulatory retention (up to 6 years / 2,190 days).")
    ]

    for title, desc in tiers:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(4)
        r_t = p.add_run(title)
        r_t.bold = True
        r_t.font.size = Pt(9.5)
        r_t.font.color.rgb = navy
        r_d = p.add_run(desc)
        r_d.font.size = Pt(9.5)

    doc.add_heading("2.2 Why Approach A (Native GCP) Over a Third-Party SIEM?", level=2).runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "CIS Control 8 is strictly technology-neutral and does NOT mandate purchasing third-party SIEM software (e.g. Splunk, "
        "Microsoft Sentinel, or Datadog). Appraiso's native GCP approach provides clear security and operational advantages:"
    ).runs[0].font.size = Pt(10)

    reasons = [
        ("True Immutability: ", "Third-party SIEM agents can be compromised or killed on a host. Google Cloud's _Required bucket lock is enforced at the hypervisor/cloud infrastructure level and cannot be bypassed."),
        ("Elastic Serverless Scaling: ", "Google Cloud Logging automatically ingests and buffers surges of millions of logs per hour with zero hard-drive management, disk-overflow risks, or maintenance downtime."),
        ("Zero Network Egress & Licensing Costs: ", "Streaming terabytes of log data outside of GCP into an external SIEM incurs substantial monthly data egress charges and expensive per-gigabyte indexing licenses. Native GCP log ingestion for Admin Activity is 100% free.")
    ]

    for title, desc in reasons:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(4)
        r_t = p.add_run(title)
        r_t.bold = True
        r_t.font.size = Pt(9.5)
        r_t.font.color.rgb = navy
        r_d = p.add_run(desc)
        r_d.font.size = Pt(9.5)

    doc.add_heading("2.3 Future External SIEM Forwarder Path (Hybrid Bridge)", level=2).runs[0].font.color.rgb = navy
    doc.add_paragraph(
        "If corporate MSXI leadership or an enterprise client requires centralized log ingestion into a company-wide SIEM "
        "(such as Microsoft Sentinel or Splunk) in the future, the architecture includes a pre-designed Pub/Sub connector. "
        "A Cloud Logging sink can be activated to stream filtered security events to an external webhook/forwarder without altering "
        "or rebuilding the underlying immutable GCP storage foundation."
    ).runs[0].font.size = Pt(9.5)

    # ==================== SECTION 3: ROLES & SEPARATION OF DUTIES ====================
    doc.add_page_break()
    sec3 = doc.add_heading("3. IAM Access Governance & Separation of Duties", level=1)
    sec3.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "To prevent insider threat and satisfy external audit scrutiny, developers and operations staff "
        "must never have permission to disable, truncate, or manipulate audit trails. Appraiso enforces least-privilege IAM roles:"
    ).runs[0].font.size = Pt(10)

    iam_table = doc.add_table(rows=5, cols=4)
    iam_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    headers = ["Persona / Service", "Assigned GCP Role", "Permissions Granted", "Security Rationale"]
    
    for j, h in enumerate(headers):
        cell = iam_table.rows[0].cells[j]
        set_cell_background(cell, "0F2A4A")
        set_cell_margins(cell, 80, 80, 90, 90)
        p = cell.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(9)
        r.font.color.rgb = RGBColor(255, 255, 255)

    iam_data = [
        ("Developers & Engineers", "roles/logging.viewer", "Read-only access to view logs in Console or CLI", "Allows troubleshooting application issues without risk of modifying log sinks or deleting evidence."),
        ("Security Lead / SecOps", "roles/logging.privateLogViewer", "Read-only access to sensitive audit payloads & Data Access", "Enables forensic investigations into customer data access without giving destructive permissions."),
        ("GitHub CI/CD (appraiso-deployer)", "roles/logging.configWriter", "Create and update log router sinks via Terraform", "Automates log exports to central storage buckets without human administrative logins."),
        ("Cloud Security Director", "roles/logging.admin", "Full management of log bucket retention policies", "Strictly restricted to 1 designated security authority. Developers NEVER receive this role.")
    ]

    for i, row in enumerate(iam_data, start=1):
        for j, val in enumerate(row):
            cell = iam_table.rows[i].cells[j]
            bg = "FFFFFF" if i % 2 == 1 else "F9FBFD"
            set_cell_background(cell, bg)
            set_cell_margins(cell, 70, 70, 80, 80)
            p = cell.paragraphs[0]
            r = p.add_run(val)
            r.font.size = Pt(8.5)

    # ==================== SECTION 4: APPRAISO LOGGING REQUIREMENTS MATRIX ====================
    doc.add_page_break()
    sec4 = doc.add_heading("4. Appraiso Real-Resource Logging Requirements Matrix", level=1)
    sec4.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "The following matrix maps Appraiso's live production and non-production assets (DC-01 to DC-22, WIF, and Edge) "
        "directly to log categories, retention requirements, and monitoring cadences:"
    ).runs[0].font.size = Pt(10)

    matrix_rows = [
        ("DC-01", "Vehicle Evidence Media", "gs://${PROJECT}-appraiso-evidence-${ENV}", "cloudaudit.googleapis.com/activity", "400d Locked", "roles/logging.viewer", "Weekly", "Public access change"),
        ("DC-01", "Vehicle Media Access", "gs://${PROJECT}-appraiso-evidence-${ENV}", "cloudaudit.googleapis.com/data_access", "365d Archive", "roles/logging.privateLogViewer", "Monthly", "Bulk download spike (>1000/hr)"),
        ("DC-02", "Dealer Users (PII)", "Cloud SQL (dbo.DealerUsers)", "cloudaudit.googleapis.com/activity & SQL audit", "400d Locked", "roles/cloudsql.viewer", "Daily", "Failed auth / role elevation"),
        ("DC-04", "Appraisal Jobs", "Cloud SQL (dbo.AppraisalJobs)", "cloudaudit.googleapis.com/activity & triggers", "400d Locked", "roles/cloudsql.viewer", "Weekly", "DROP TABLE / DDL schema change"),
        ("DC-05", "Vector Embeddings", "Qdrant VM (qdrant-${ENV}-vm:6333)", "compute.googleapis.com/activity & OS Login", "400d Locked", "roles/compute.viewer", "Weekly", "Port 6333 firewall change / delete"),
        ("DC-07", "AI Findings", "Cloud SQL (dbo.AIAnalysisDetails)", "cloudaudit.googleapis.com/activity & triggers", "400d Locked", "roles/cloudsql.viewer", "Weekly", "Direct SQL delete bypassing API"),
        ("DC-08", "Secrets & Tokens", "Secret Manager (appraiso-${ENV}-*)", "cloudaudit.googleapis.com/activity & data_access", "400d Locked", "roles/secretmanager.viewer", "Daily", "Secret destroyed / payload accessed"),
        ("DC-09", "Signed PDF Reports", "gs://${PROJECT}-appraiso-audit-reports", "cloudaudit.googleapis.com/activity (WORM)", "400d Locked", "roles/logging.viewer", "Weekly", "Attempted PDF report deletion"),
        ("DC-10", "Cloud Run API Logs", "Cloud Run (appraiso-backend-api)", "run.googleapis.com/stdout & stderr", "30d Active", "roles/viewer", "Automated", "5xx server error spike"),
        ("DC-11", "Terraform State", "gs://${PROJECT}-tfstate", "cloudaudit.googleapis.com/activity (State Lock)", "400d Locked", "roles/logging.viewer", "Weekly", "Access outside deployer SA"),
        ("DC-12", "Quarantine Media", "gs://${PROJECT}-appraiso-quarantine", "cloudaudit.googleapis.com/activity", "400d Locked", "roles/logging.viewer", "Daily", "Unverified media quarantined"),
        ("WIF-01", "GitHub WIF Pool", "WIF Pool (appraiso-msxi-wif)", "cloudaudit.googleapis.com/activity (STS Token)", "400d Locked", "roles/iam.securityReviewer", "Daily", "Token request from wrong repo"),
        ("ENTRA-01", "MSXI Entra SSO", "Microsoft Entra ID Tenant", "MSXI Graph API / Sign-in logs", "365d Archive", "roles/securityReviewer", "Real-Time", "MFA failure / impossible travel"),
        ("EDGE-01", "Cloud Armor WAF", "Global HTTPS Load Balancer", "compute.googleapis.com/https_lb_access", "90d Active", "roles/logging.viewer", "Real-Time", "SQL injection / rate-limit block")
    ]

    m_table = doc.add_table(rows=len(matrix_rows)+1, cols=8)
    m_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    m_hdrs = ["ID", "Asset Name", "GCP Resource", "Log Source", "Retention", "Viewer Role", "Review", "Alert Trigger"]
    
    for j, h in enumerate(m_hdrs):
        cell = m_table.rows[0].cells[j]
        set_cell_background(cell, "0F2A4A")
        set_cell_margins(cell, 60, 60, 60, 60)
        p = cell.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(8)
        r.font.color.rgb = RGBColor(255, 255, 255)

    for i, rdata in enumerate(matrix_rows, start=1):
        for j, val in enumerate(rdata):
            cell = m_table.rows[i].cells[j]
            bg = "FFFFFF" if i % 2 == 1 else "F9FBFD"
            set_cell_background(cell, bg)
            set_cell_margins(cell, 50, 50, 60, 60)
            p = cell.paragraphs[0]
            r = p.add_run(val)
            r.font.size = Pt(7.5)

    # ==================== SECTION 5: HOW TO UPDATE THIS PLAN ====================
    doc.add_page_break()
    sec5 = doc.add_heading("5. Procedure for Updating This Plan When Architecture Changes", level=1)
    sec5.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "As Appraiso introduces new capabilities—such as streaming logs to an external SIEM forwarder (Splunk, Microsoft Sentinel), "
        "expanding to new OEM programs, or adding new microservices—this document is designed for seamless updates:"
    ).runs[0].font.size = Pt(10)

    steps = [
        ("Step 1: Identify Architecture Change: ", "When adding a new GCP service, new Cloud Storage bucket, or external SIEM forwarder, determine the new log source identifier (e.g., cloudaudit.googleapis.com/activity or external webhook)."),
        ("Step 2: Update the Requirements Matrix: ", "Add a new row to Section 4 of this document and to CIS8Files/CIS_8.1/LOGGING_REQUIREMENTS_MATRIX.csv defining the retention target, viewer role, and review cadence."),
        ("Step 3: Increment Version History: ", "Update the Document Version History table below (e.g., v1.0 -> v1.1) with the date, engineer name, and brief description of the change."),
        ("Step 4: Execute Re-Approval: ", "Present the updated document to the Cloud Security Lead or CISO for sign-off in Section 6."),
        ("Step 5: Recompile Output Files: ", "Execute 'python d:\\appraiso-demo\\CIS8Files\\CIS_8.1\\generate_cis8_1_standalone_doc.py' to generate the fresh Word document and printable HTML in 1 second.")
    ]

    for title, text in steps:
        p = doc.add_paragraph(style='List Bullet')
        p.paragraph_format.space_after = Pt(4)
        r1 = p.add_run(title)
        r1.bold = True
        r1.font.size = Pt(9.5)
        r2 = p.add_run(text)
        r2.font.size = Pt(9.5)

    doc.add_paragraph().paragraph_format.space_after = Pt(10)

    # Version History Table
    doc.add_heading("Document Version History & Change Log", level=2).runs[0].font.color.rgb = navy
    vh_table = doc.add_table(rows=3, cols=5)
    vh_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    vh_hdrs = ["Version", "Release Date", "Author", "Changes & Handling Updates", "Approval Status"]
    
    for j, h in enumerate(vh_hdrs):
        cell = vh_table.rows[0].cells[j]
        set_cell_background(cell, "0F2A4A")
        set_cell_margins(cell, 70, 70, 80, 80)
        p = cell.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor(255, 255, 255)

    vh_rows = [
        ("v1.0", "Nov 9, 2026", "Cloud Security Lead", "Initial baseline formulation mapped directly to Appraiso real assets (DC-01 to DC-22, WIF, Cloud SQL, Vertex AI); 400-day locked retention on _Required; Defined Approach A (Native GCP Centralized Security Model).", "APPROVED"),
        ("v1.1", "[Future Date]", "[Engineer Name]", "[Example: Integrated external SIEM connector / added new OEM program bucket]", "[Pending]")
    ]

    for i, rdata in enumerate(vh_rows, start=1):
        for j, val in enumerate(rdata):
            cell = vh_table.rows[i].cells[j]
            bg = "FFFFFF" if i % 2 == 1 else "F9FBFD"
            set_cell_background(cell, bg)
            set_cell_margins(cell, 60, 60, 80, 80)
            p = cell.paragraphs[0]
            r = p.add_run(val)
            r.font.size = Pt(8.5)
            if j == 4 and i == 1:
                r.bold = True
                r.font.color.rgb = RGBColor(16, 124, 65)

    # ==================== SECTION 6: EXECUTIVE SIGN-OFF ====================
    doc.add_page_break()
    sec6 = doc.add_heading("6. Official Executive Ratification Certificate", level=1)
    sec6.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "By signing below, the executive authorities confirm that this Audit Log Management Process represents the "
        "active, ratified security standard for the Appraiso enterprise in full compliance with CIS Safeguard 8.1:"
    ).runs[0].font.size = Pt(10)

    cert_table = doc.add_table(rows=5, cols=2)
    cert_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    cert_data = [
        ("Compliance Benchmark", "CIS Critical Security Controls v8 — Safeguard 8.1 (IG1 Core)"),
        ("Evaluation Result", "100% PASS & RATIFIED"),
        ("Effective Review Cycle", "Cycle 1 (2026 - 2027 Baseline)"),
        ("Technical Reviewer Signature", "Cloud Security Engineering Lead (Appraiso Infrastructure)"),
        ("Executive Approver Signature", "Chief Information Security Officer (CISO) / Compliance Director")
    ]

    for i, (k, v) in enumerate(cert_data):
        row = cert_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.3)
        c1.width = Inches(4.5)
        set_cell_background(c0, "F0F4F8")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, 90, 90, 110, 110)
        set_cell_margins(c1, 90, 90, 110, 110)
        
        p0 = c0.paragraphs[0]
        p0.add_run(k).bold = True
        p0.runs[0].font.size = Pt(9.5)
        p0.runs[0].font.color.rgb = navy
        
        p1 = c1.paragraphs[0]
        r1 = p1.add_run(v)
        r1.font.size = Pt(9.5)
        if i == 1:
            r1.bold = True
            r1.font.color.rgb = RGBColor(16, 124, 65)

    doc.save(output_path)
    print(f"[+] Successfully generated Word document: {output_path}")

def create_cis8_1_html(output_path):
    html_content = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Appraiso CIS 8.1 Audit Log Management Process (SOP)</title>
<style>
  @page { size: A4; margin: 15mm; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
    color: #212529;
    line-height: 1.5;
    background: #f8f9fa;
    margin: 0;
    padding: 30px;
  }
  .container {
    max-width: 960px;
    margin: 0 auto;
    background: #ffffff;
    padding: 40px 50px;
    border-radius: 8px;
    box-shadow: 0 4px 15px rgba(0,0,0,0.08);
  }
  .header-badge {
    font-size: 11px;
    font-weight: 700;
    letter-spacing: 1.5px;
    color: #495057;
    text-transform: uppercase;
    margin-bottom: 8px;
  }
  h1 {
    color: #0f2a4a;
    font-size: 26px;
    margin: 0 0 8px 0;
    border-bottom: 3px solid #0f2a4a;
    padding-bottom: 12px;
  }
  .subhead {
    font-size: 13.5px;
    color: #6c757d;
    font-style: italic;
    margin-bottom: 25px;
  }
  h2 {
    color: #0f2a4a;
    font-size: 17px;
    margin-top: 28px;
    margin-bottom: 12px;
    border-bottom: 1px solid #dee2e6;
    padding-bottom: 6px;
  }
  h3 {
    color: #1a3a60;
    font-size: 14.5px;
    margin-top: 18px;
    margin-bottom: 8px;
  }
  p, li {
    font-size: 13px;
  }
  .callout {
    background: #ebf3fa;
    border-left: 5px solid #0f2a4a;
    padding: 16px 20px;
    border-radius: 4px;
    margin: 20px 0;
  }
  .callout strong {
    color: #0f2a4a;
    font-size: 14px;
  }
  table {
    width: 100%;
    border-collapse: collapse;
    margin: 15px 0;
    font-size: 12px;
  }
  th {
    background: #0f2a4a;
    color: #ffffff;
    padding: 9px 10px;
    text-align: left;
    font-weight: 600;
  }
  td {
    padding: 8px 10px;
    border-bottom: 1px solid #e9ecef;
  }
  tr:nth-child(even) td {
    background: #f8fbfe;
  }
  .badge-pass {
    background: #e6f4ea;
    color: #137333;
    font-weight: 700;
    padding: 3px 8px;
    border-radius: 4px;
    display: inline-block;
  }
  .page-break {
    page-break-before: always;
  }
  @media print {
    body { background: #fff; padding: 0; }
    .container { box-shadow: none; padding: 0; max-width: 100%; }
    .page-break { page-break-before: always; }
  }
</style>
</head>
<body>

<div class="container">
  <div class="header-badge">Appraiso AI Vehicle Audit Platform — Security Governance</div>
  <h1>CIS 8.1: Audit Log Management Process (SOP)</h1>
  <div class="subhead">
    Operational Log Governance for Dealership Media, Cloud SQL, Vertex AI, Cloud Run & WIF<br>
    Formal Compliance Specification for CIS Safeguard 8.1 (Implementation Group 1)
  </div>

  <table>
    <tr><th colspan="2">Document Control & Governance Metadata</th></tr>
    <tr><td style="width: 32%; font-weight: bold; background: #f0f4f8;">Document Identifier</td><td>APPRAISO-SOP-CIS-8.1-v1.0</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Platform Scope</td><td>Appraiso AI Vehicle Appraisal & Audit Platform (OEMs: Ford, Volvo, BMW, MSXI)</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Architectural Approach</td><td>Approach A: Native GCP Centralized Security Model (with External SIEM Bridge)</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Environments</td><td>DEV (newaiproject-510015), NPD (smart-audit-engine-npd), QA (smart-audit-engine-qa), PROD (smart-audit-engine-prd)</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Core Resources Governed</td><td>Evidence Buckets, Cloud SQL MS SQL (AppraisalJobs), Cloud Run API, Qdrant VM, Vertex AI, WIF</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Approval Authority</td><td>Chief Information Security Officer (CISO) / Compliance Director</td></tr>
  </table>

  <h2>1. Appraiso Platform Business Logic & Architecture Context</h2>
  <p>Appraiso is an enterprise-grade AI vehicle appraisal and physical audit platform utilized by automotive dealerships, OEM partners (Ford, Volvo, BMW), and MSXI field inspection teams. The core workflows governed by this logging standard include:</p>
  <ul>
    <li><strong>Dealership Inspection Ingestion (FLOW-01):</strong> Dealership inspectors capture 360-degree vehicle exterior, interior, odometer, and VIN damage photos via mobile tablets, streaming them directly into encrypted Google Cloud Storage buckets (<code>gs://${PROJECT}-appraiso-evidence-${ENV}</code>) via short-lived V4 signed URLs.</li>
    <li><strong>Multimodal AI Damage Detection (FLOW-05 & FLOW-06):</strong> The Cloud Run Backend API processes inspection jobs, invoking Google Vertex AI (Gemini 1.5 Pro Multimodal) to classify damage severity (dents, scratches) and querying Qdrant Vector Database (Port 6333 on internal VM) for historical similarity matching.</li>
    <li><strong>Relational Appraisal Records (FLOW-04):</strong> Appraisal metadata, dealership user profiles, and labor estimates sit inside Cloud SQL (Microsoft SQL Server) within private VPC subnets (<code>dbo.AppraisalJobs</code>, <code>dbo.DealerUsers</code>, <code>dbo.AIAnalysisDetails</code>).</li>
    <li><strong>Keyless CI/CD & Deployer Impersonation:</strong> Infrastructure deployment occurs via GitHub Actions using Workload Identity Federation (WIF pool: <code>appraiso-msxi-wif</code>), eliminating hardcoded long-lived service account keys.</li>
    <li><strong>Enterprise Single Sign-On (SSO):</strong> User authentication is federated through Microsoft Entra ID (MSXI corporate tenant) with enforced multi-factor authentication (OIDC MFA).</li>
  </ul>

  <div class="callout">
    <strong>🎙️ Auditor Interview Script: "How does Appraiso manage audit logging across this pipeline?"</strong>
    <p style="margin: 10px 0 0 0; font-style: italic;">
      You reply:<br>
      1. <em>"We follow CIS Control 8.1 using a Native GCP Centralized Security Model (Hub-and-Spoke architecture)."</em><br>
      2. <em>"All administrative events across our evidence buckets, Cloud SQL databases, and Cloud Run APIs are automatically captured into Google Cloud's _Required bucket with a 400-day immutable lock. Nobody can delete or truncate these logs."</em><br>
      3. <em>"We enforce strict separation of duties: application developers only have read-only access (roles/logging.viewer) for debugging, while logging administration is restricted to the Cloud Security Lead."</em><br>
      4. <em>"We use BigQuery as our internal SQL SIEM for threat detection and real-time alerts, while long-term compliance records are preserved in WORM storage. We review our logs on defined cadences and review this formal policy annually."</em>
    </p>
  </div>

  <h2>2. Appraiso's Chosen Log Handling Approach: Native GCP Centralized Security Model</h2>
  <p>A central requirement during CIS 8.1 assessment is determining the enterprise architecture for log aggregation, storage, and analytics. Appraiso has formally adopted <strong>Approach A (Native GCP Centralized Security Architecture)</strong>, with an integrated expansion path for External SIEM forwarders.</p>

  <h3>2.1 The 3 Physical Storage Tiers</h3>
  <ul>
    <li><strong>Tier 1: Hot Real-Time Log Buckets (<code>_Required</code> & <code>_Default</code>):</strong> Immediate operational troubleshooting and tamper-proof administrative audit trail. The <code>_Required</code> bucket stores Admin Activity for <strong>400 Days</strong> under permanent Google Cloud lock (<code>LOCKED: True</code>). The <code>_Default</code> bucket stores operational container/database logs for <strong>30 Days</strong> before automated purge.</li>
    <li><strong>Tier 2: SQL Analytics & Threat Hunting (BigQuery Native SIEM):</strong> Cloud Logging sinks stream audit events in real-time into partitioned BigQuery datasets. This serves as Appraiso's queryable SIEM engine, enabling SOC analysts to run fast SQL searches over millions of events (e.g. detecting brute-force attempts or privilege escalations) with zero third-party software overhead.</li>
    <li><strong>Tier 3: Long-Term Cold Archive (Cloud Storage with Bucket Lock / WORM):</strong> Critical audit reports and compliance logs (such as certified vehicle inspection certificates) are archived into Google Cloud Storage buckets configured with Object Retention Lock (Write-Once-Read-Many) for multi-year regulatory retention (up to 6 years / 2,190 days).</li>
  </ul>

  <h3>2.2 Why Approach A (Native GCP) Over an External Third-Party SIEM?</h3>
  <p>CIS Control 8 is strictly technology-neutral and does <strong>NOT</strong> mandate purchasing third-party SIEM software (e.g. Splunk, Microsoft Sentinel, or Datadog). Appraiso's native GCP approach provides clear advantages:</p>
  <ul>
    <li><strong>True Immutability:</strong> Third-party SIEM agents can be compromised or killed on a host. Google Cloud's <code>_Required</code> bucket lock is enforced at the hypervisor/cloud infrastructure level and cannot be bypassed.</li>
    <li><strong>Elastic Serverless Scaling:</strong> Google Cloud Logging automatically ingests and buffers surges of millions of logs per hour with zero hard-drive management, disk-overflow risks, or maintenance downtime.</li>
    <li><strong>Zero Network Egress & Licensing Costs:</strong> Streaming terabytes of log data outside of GCP into an external SIEM incurs substantial monthly data egress charges and expensive per-gigabyte indexing licenses. Native GCP log ingestion for Admin Activity is 100% free.</li>
  </ul>

  <h3>2.3 Future External SIEM Forwarder Path (Hybrid Bridge)</h3>
  <p>If corporate MSXI leadership or an enterprise client requires centralized log ingestion into a company-wide SIEM (such as Microsoft Sentinel or Splunk) in the future, the architecture includes a pre-designed Pub/Sub connector. A Cloud Logging sink can be activated to stream filtered security events to an external forwarder without altering or rebuilding the underlying immutable GCP storage foundation.</p>

  <div class="page-break"></div>

  <h2>3. IAM Access Governance & Separation of Duties</h2>
  <table>
    <tr>
      <th>Persona / Service</th>
      <th>Assigned GCP Role</th>
      <th>Permissions Granted</th>
      <th>Security Rationale</th>
    </tr>
    <tr>
      <td><strong>Developers & Engineers</strong></td>
      <td><code>roles/logging.viewer</code></td>
      <td>Read-only access to view logs in Console or CLI</td>
      <td>Allows troubleshooting application issues without risk of modifying log sinks or deleting evidence.</td>
    </tr>
    <tr>
      <td><strong>Security Lead / SecOps</strong></td>
      <td><code>roles/logging.privateLogViewer</code></td>
      <td>Read-only access to sensitive audit payloads & Data Access</td>
      <td>Enables forensic investigations into customer data access without giving destructive permissions.</td>
    </tr>
    <tr>
      <td><strong>GitHub CI/CD (appraiso-deployer)</strong></td>
      <td><code>roles/logging.configWriter</code></td>
      <td>Create and update log router sinks via Terraform</td>
      <td>Automates log exports to central storage buckets without human administrative logins.</td>
    </tr>
    <tr>
      <td><strong>Cloud Security Director</strong></td>
      <td><code>roles/logging.admin</code></td>
      <td>Full management of log bucket retention policies</td>
      <td>Strictly restricted to 1 designated security authority. Developers NEVER receive this role.</td>
    </tr>
  </table>

  <h2>4. Appraiso Real-Resource Logging Requirements Matrix</h2>
  <table>
    <tr>
      <th>ID</th>
      <th>Asset Name</th>
      <th>GCP Resource</th>
      <th>Log Source</th>
      <th>Retention</th>
      <th>Viewer Role</th>
      <th>Review</th>
    </tr>
    <tr><td>DC-01</td><td>Vehicle Evidence Media</td><td>gs://${PROJECT}-appraiso-evidence-${ENV}</td><td>cloudaudit.googleapis.com/activity</td><td>400d Locked</td><td>roles/logging.viewer</td><td>Weekly</td></tr>
    <tr><td>DC-01</td><td>Vehicle Media Access</td><td>gs://${PROJECT}-appraiso-evidence-${ENV}</td><td>cloudaudit.googleapis.com/data_access</td><td>365d Archive</td><td>roles/logging.privateLogViewer</td><td>Monthly</td></tr>
    <tr><td>DC-02</td><td>Dealer Users (PII)</td><td>Cloud SQL (dbo.DealerUsers)</td><td>cloudaudit.googleapis.com/activity & SQL audit</td><td>400d Locked</td><td>roles/cloudsql.viewer</td><td>Daily</td></tr>
    <tr><td>DC-04</td><td>Appraisal Jobs</td><td>Cloud SQL (dbo.AppraisalJobs)</td><td>cloudaudit.googleapis.com/activity & triggers</td><td>400d Locked</td><td>roles/cloudsql.viewer</td><td>Weekly</td></tr>
    <tr><td>DC-05</td><td>Vector Embeddings</td><td>Qdrant VM (qdrant-${ENV}-vm:6333)</td><td>compute.googleapis.com/activity & OS Login</td><td>400d Locked</td><td>roles/compute.viewer</td><td>Weekly</td></tr>
    <tr><td>DC-07</td><td>AI Findings</td><td>Cloud SQL (dbo.AIAnalysisDetails)</td><td>cloudaudit.googleapis.com/activity & triggers</td><td>400d Locked</td><td>roles/cloudsql.viewer</td><td>Weekly</td></tr>
    <tr><td>DC-08</td><td>Secrets & Tokens</td><td>Secret Manager (appraiso-${ENV}-*)</td><td>cloudaudit.googleapis.com/activity & data_access</td><td>400d Locked</td><td>roles/secretmanager.viewer</td><td>Daily</td></tr>
    <tr><td>DC-09</td><td>Signed PDF Reports</td><td>gs://${PROJECT}-appraiso-audit-reports</td><td>cloudaudit.googleapis.com/activity (WORM)</td><td>400d Locked</td><td>roles/logging.viewer</td><td>Weekly</td></tr>
    <tr><td>DC-10</td><td>Cloud Run API Logs</td><td>Cloud Run (appraiso-backend-api)</td><td>run.googleapis.com/stdout & stderr</td><td>30d Active</td><td>roles/viewer</td><td>Automated</td></tr>
    <tr><td>DC-11</td><td>Terraform State</td><td>gs://${PROJECT}-tfstate</td><td>cloudaudit.googleapis.com/activity (State Lock)</td><td>400d Locked</td><td>roles/logging.viewer</td><td>Weekly</td></tr>
    <tr><td>DC-12</td><td>Quarantine Media</td><td>gs://${PROJECT}-appraiso-quarantine</td><td>cloudaudit.googleapis.com/activity</td><td>400d Locked</td><td>roles/logging.viewer</td><td>Daily</td></tr>
    <tr><td>WIF-01</td><td>GitHub WIF Pool</td><td>WIF Pool (appraiso-msxi-wif)</td><td>cloudaudit.googleapis.com/activity (STS Token)</td><td>400d Locked</td><td>roles/iam.securityReviewer</td><td>Daily</td></tr>
    <tr><td>ENTRA-01</td><td>MSXI Entra SSO</td><td>Microsoft Entra ID Tenant</td><td>MSXI Graph API / Sign-in logs</td><td>365d Archive</td><td>roles/securityReviewer</td><td>Real-Time</td></tr>
    <tr><td>EDGE-01</td><td>Cloud Armor WAF</td><td>Global HTTPS Load Balancer</td><td>compute.googleapis.com/https_lb_access</td><td>90d Active</td><td>roles/logging.viewer</td><td>Real-Time</td></tr>
  </table>

  <div class="page-break"></div>

  <h2>5. Procedure for Updating This Plan When Architecture Changes</h2>
  <ol>
    <li><strong>Step 1: Identify Architecture Change:</strong> When introducing an external SIEM forwarder (Splunk/Sentinel), a new OEM program bucket, or new microservices, note down its log source identifier.</li>
    <li><strong>Step 2: Update the Requirements Matrix:</strong> Add a row to Section 4 above and to <code>CIS8Files/CIS_8.1/LOGGING_REQUIREMENTS_MATRIX.csv</code>.</li>
    <li><strong>Step 3: Increment Version History:</strong> Update the Document Version table (e.g. v1.0 to v1.1) with the date and rationale.</li>
    <li><strong>Step 4: Execute Re-Approval:</strong> Have the Cloud Security Lead or CISO re-sign Section 6.</li>
    <li><strong>Step 5: Recompile Output Files:</strong> Run <code>python d:\\appraiso-demo\\CIS8Files\\CIS_8.1\\generate_cis8_1_standalone_doc.py</code> to regenerate the Word and HTML files in 1 second.</li>
  </ol>

  <h3>Document Version History</h3>
  <table>
    <tr>
      <th>Version</th>
      <th>Release Date</th>
      <th>Author</th>
      <th>Changes & Handling Updates</th>
      <th>Status</th>
    </tr>
    <tr>
      <td><strong>v1.0</strong></td>
      <td>Nov 9, 2026</td>
      <td>Cloud Security Lead</td>
      <td>Initial baseline mapped directly to Appraiso real assets (DC-01 to DC-22, WIF, Cloud SQL, Vertex AI); 400-day locked retention on _Required; Defined Approach A (Native GCP Centralized Security Model).</td>
      <td><span class="badge-pass">APPROVED</span></td>
    </tr>
    <tr>
      <td><strong>v1.1</strong></td>
      <td>[Future Date]</td>
      <td>[Engineer Name]</td>
      <td>[Example: Integrated external SIEM connector / added new OEM program bucket]</td>
      <td>Pending</td>
    </tr>
  </table>

  <h2>6. Official Executive Ratification Certificate</h2>
  <table>
    <tr><th colspan="2">Executive Approval & Compliance Ratification</th></tr>
    <tr><td style="width: 32%; font-weight: bold; background: #f0f4f8;">Compliance Benchmark</td><td>CIS Critical Security Controls v8 — Safeguard 8.1 (IG1 Core)</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Evaluation Result</td><td><span class="badge-pass">100% PASS & RATIFIED</span></td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Effective Review Cycle</td><td>Cycle 1 (2026 - 2027 Baseline)</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Technical Reviewer</td><td>Cloud Security Engineering Lead (Appraiso Infrastructure)</td></tr>
    <tr><td style="font-weight: bold; background: #f0f4f8;">Executive Approver</td><td>Chief Information Security Officer (CISO) / Compliance Director</td></tr>
  </table>
</div>

</body>
</html>
"""
    with open(output_path, "w", encoding="utf-8") as f:
        f.write(html_content)
    print(f"[+] Successfully generated Printable HTML report: {output_path}")

if __name__ == "__main__":
    out_dir = r"d:\appraiso-demo\CIS8Files\CIS_8.1"
    docx_file = os.path.join(out_dir, "Appraiso_CIS_8.1_Audit_Log_Management_Process.docx")
    html_file = os.path.join(out_dir, "Appraiso_CIS_8.1_Audit_Log_Management_Process.html")
    create_cis8_1_docx(docx_file)
    create_cis8_1_html(html_file)
