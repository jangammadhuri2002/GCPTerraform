"""
Generates the formal enterprise-grade Word document (.docx) for CIS Control 8 (Safeguards 8.1, 8.2, and 8.3)
specifically mapped to Appraiso's real business logic, data categories (DC-01 to DC-22),
and live GCP architecture.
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

def create_document():
    doc = Document()

    for section in doc.sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    navy = RGBColor(15, 42, 74)
    slate = RGBColor(70, 80, 95)

    # Title
    title_p = doc.add_paragraph()
    title_p.paragraph_format.space_before = Pt(20)
    title_p.paragraph_format.space_after = Pt(4)
    run_org = title_p.add_run("APPRAISO ENTERPRISE SECURITY GOVERNANCE")
    run_org.font.size = Pt(12)
    run_org.font.bold = True
    run_org.font.color.rgb = slate

    h1_p = doc.add_paragraph()
    h1_p.paragraph_format.space_after = Pt(8)
    run_h1 = h1_p.add_run("CIS Control 8: Audit Log Management")
    run_h1.font.size = Pt(24)
    run_h1.font.bold = True
    run_h1.font.color.rgb = navy

    sub_p = doc.add_paragraph()
    sub_p.paragraph_format.space_after = Pt(20)
    run_sub = sub_p.add_run("Audit Log Process, Ingestion Architecture & Storage Adequacy for Appraiso\nFormal Compliance Specification for CIS Safeguards 8.1, 8.2, and 8.3 (IG1 Core)")
    run_sub.font.size = Pt(13)
    run_sub.font.italic = True
    run_sub.font.color.rgb = slate

    # Metadata Table
    meta_table = doc.add_table(rows=6, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_table.autofit = False

    metadata = [
        ("Document Identifier", "POL-SEC-CIS-8.1-SPEC-v1.0"),
        ("Compliance Framework", "CIS Critical Security Controls Version 8 (Implementation Group 1)"),
        ("Platform & Scope", "Appraiso AI Vehicle Appraisal Platform (DEV: newaiproject-510015, NPD, QA, PROD)"),
        ("Governed Resources", "Evidence Buckets, Cloud SQL MS SQL (AppraisalJobs), Cloud Run, Qdrant VM, Vertex AI, WIF"),
        ("Effective & Review Date", "Effective: November 9, 2026 | Next Mandatory Annual Review: November 2027"),
        ("Document Owner & Approval", "Cloud Security Lead | Approved by Head of InfoSec & Compliance (MSXI / Appraiso)")
    ]

    for i, (k, v) in enumerate(metadata):
        row = meta_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.2)
        c1.width = Inches(4.6)
        set_cell_background(c0, "F0F4F8")
        set_cell_background(c1, "FAFAFA")
        set_cell_margins(c0, 80, 80, 120, 120)
        set_cell_margins(c1, 80, 80, 120, 120)
        
        p0 = c0.paragraphs[0]
        p0.add_run(k).bold = True
        p0.runs[0].font.size = Pt(9.5)
        p0.runs[0].font.color.rgb = navy
        
        p1 = c1.paragraphs[0]
        p1.add_run(v)
        p1.runs[0].font.size = Pt(9.5)

    doc.add_page_break()

    # Executive Summary
    sec1 = doc.add_heading("1. Executive Summary & Compliance Scorecard", level=1)
    sec1.runs[0].font.color.rgb = navy

    doc.add_paragraph(
        "This compliance specification connects CIS Control 8 (Audit Log Management) directly to Appraiso's real-world "
        "business logic as an AI-powered vehicle appraisal platform. It establishes the logging governance for dealership "
        "inspection media, Cloud SQL relational appraisal records, Vertex AI vision inference, and keyless Workload Identity Federation (WIF)."
    ).runs[0].font.size = Pt(10)

    sc_table = doc.add_table(rows=4, cols=4)
    sc_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    headers = ["Safeguard", "Title", "IG Level", "Compliance Status"]
    for j, h in enumerate(headers):
        cell = sc_table.rows[0].cells[j]
        set_cell_background(cell, "0F2A4A")
        set_cell_margins(cell, 100, 100, 120, 120)
        p = cell.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(9.5)
        r.font.color.rgb = RGBColor(255, 255, 255)

    sc_rows = [
        ("CIS 8.1", "Establish & Maintain an Audit Log Management Process", "IG1 (Core)", "100% COMPLIANT & RATIFIED"),
        ("CIS 8.2", "Collect Audit Logs", "IG1 (Core)", "100% ACTIVE & VERIFIED"),
        ("CIS 8.3", "Ensure Adequate Audit Log Storage", "IG1 (Core)", "100% PASS (400 Days Locked)")
    ]

    for i, row_data in enumerate(sc_rows, start=1):
        for j, val in enumerate(row_data):
            cell = sc_table.rows[i].cells[j]
            bg = "FFFFFF" if i % 2 == 1 else "F9FBFD"
            set_cell_background(cell, bg)
            set_cell_margins(cell, 80, 80, 100, 100)
            p = cell.paragraphs[0]
            r = p.add_run(val)
            r.font.size = Pt(9)
            if j == 3:
                r.bold = True
                r.font.color.rgb = RGBColor(16, 124, 65)

    doc.add_page_break()

    # Section 2: Real Resources Matrix
    sec2 = doc.add_heading("2. Appraiso Real-Resource Logging Requirements Matrix", level=1)
    sec2.runs[0].font.color.rgb = navy

    matrix_rows = [
        ("DC-01", "Vehicle Evidence Media", "gs://${PROJECT}-appraiso-evidence-${ENV}", "cloudaudit.googleapis.com/activity", "400d Locked", "roles/logging.viewer", "Weekly"),
        ("DC-01", "Vehicle Media Access", "gs://${PROJECT}-appraiso-evidence-${ENV}", "cloudaudit.googleapis.com/data_access", "365d Archive", "roles/logging.privateLogViewer", "Monthly"),
        ("DC-02", "Dealer Users (PII)", "Cloud SQL (dbo.DealerUsers)", "cloudaudit.googleapis.com/activity & SQL audit", "400d Locked", "roles/cloudsql.viewer", "Daily"),
        ("DC-04", "Appraisal Jobs", "Cloud SQL (dbo.AppraisalJobs)", "cloudaudit.googleapis.com/activity & triggers", "400d Locked", "roles/cloudsql.viewer", "Weekly"),
        ("DC-05", "Vector Embeddings", "Qdrant VM (qdrant-${ENV}-vm:6333)", "compute.googleapis.com/activity & OS Login", "400d Locked", "roles/compute.viewer", "Weekly"),
        ("DC-07", "AI Findings", "Cloud SQL (dbo.AIAnalysisDetails)", "cloudaudit.googleapis.com/activity & triggers", "400d Locked", "roles/cloudsql.viewer", "Weekly"),
        ("DC-08", "Secrets & Tokens", "Secret Manager (appraiso-${ENV}-*)", "cloudaudit.googleapis.com/activity & data_access", "400d Locked", "roles/secretmanager.viewer", "Daily"),
        ("DC-09", "Signed PDF Reports", "gs://${PROJECT}-appraiso-audit-reports", "cloudaudit.googleapis.com/activity (WORM)", "400d Locked", "roles/logging.viewer", "Weekly"),
        ("DC-10", "Cloud Run API Logs", "Cloud Run (appraiso-backend-api)", "run.googleapis.com/stdout & stderr", "30d Active", "roles/viewer", "Automated"),
        ("DC-11", "Terraform State", "gs://${PROJECT}-tfstate", "cloudaudit.googleapis.com/activity (State Lock)", "400d Locked", "roles/logging.viewer", "Weekly"),
        ("DC-12", "Quarantine Media", "gs://${PROJECT}-appraiso-quarantine", "cloudaudit.googleapis.com/activity", "400d Locked", "roles/logging.viewer", "Daily"),
        ("WIF-01", "GitHub WIF Pool", "WIF Pool (appraiso-msxi-wif)", "cloudaudit.googleapis.com/activity (STS Token)", "400d Locked", "roles/iam.securityReviewer", "Daily"),
        ("ENTRA-01", "MSXI Entra SSO", "Microsoft Entra ID Tenant", "MSXI Graph API / Sign-in logs", "365d Archive", "roles/securityReviewer", "Real-Time"),
        ("EDGE-01", "Cloud Armor WAF", "Global HTTPS Load Balancer", "compute.googleapis.com/https_lb_access", "90d Active", "roles/logging.viewer", "Real-Time")
    ]

    m_table = doc.add_table(rows=len(matrix_rows)+1, cols=7)
    m_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    m_hdrs = ["ID", "Asset Name", "GCP Resource", "Log Source", "Retention", "Viewer Role", "Review"]
    
    for j, h in enumerate(m_hdrs):
        cell = m_table.rows[0].cells[j]
        set_cell_background(cell, "0F2A4A")
        set_cell_margins(cell, 70, 70, 70, 70)
        p = cell.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor(255, 255, 255)

    for i, rdata in enumerate(matrix_rows, start=1):
        for j, val in enumerate(rdata):
            cell = m_table.rows[i].cells[j]
            bg = "FFFFFF" if i % 2 == 1 else "F9FBFD"
            set_cell_background(cell, bg)
            set_cell_margins(cell, 55, 55, 70, 70)
            p = cell.paragraphs[0]
            r = p.add_run(val)
            r.font.size = Pt(8)

    # Save
    out_dir = r"d:\appraiso-demo\CIS8Files"
    out_path = os.path.join(out_dir, "Appraiso_CIS_8_Audit_Log_Management_Process_and_Evidence.docx")
    doc.save(out_path)
    print(f"[+] Successfully generated Word document: {out_path}")

if __name__ == "__main__":
    create_document()
