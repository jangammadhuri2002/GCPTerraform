#!/usr/bin/env python3
"""
Appraiso CIS 17.3 Standalone Document Generator
================================================
Generates a Word (.docx) and HTML companion document for
CIS Control 17.3 — Establish and Maintain an Enterprise Process for Reporting Incidents

Usage:
    pip install python-docx
    python generate_cis17_3_standalone_doc.py

Outputs:
    Appraiso_CIS_17.3_Incident_Reporting_Process.docx
    Appraiso_CIS_17.3_Incident_Reporting_Process.html

Organization : Appraiso by MSX International (MSXI)
GCP Project  : newaiproject-510015
Policy ID    : POL-SEC-CIS-17.3
Effective    : November 18, 2026
Author       : Head of Cloud Security, Appraiso MSXI
"""

import csv
import os
import sys
from datetime import datetime
from pathlib import Path

# ---------------------------------------------------------------------------
# Dependency check
# ---------------------------------------------------------------------------
try:
    from docx import Document
    from docx.shared import Inches, Pt, RGBColor
    from docx.enum.text import WD_ALIGN_PARAGRAPH
    from docx.enum.table import WD_TABLE_ALIGNMENT
    from docx.oxml.ns import qn
    from docx.oxml import OxmlElement
except ImportError:
    print("ERROR: python-docx is required. Install with: pip install python-docx")
    sys.exit(1)

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
SCRIPT_DIR   = Path(__file__).parent.resolve()
EVIDENCE_CSV = SCRIPT_DIR / "CIS_17_3_AUDITOR_EVIDENCE.csv"
MATRIX_CSV   = SCRIPT_DIR / "CIS_17_3_INCIDENT_REPORTING_PROCEDURE_MATRIX.csv"
POLICY_MD    = SCRIPT_DIR / "APPRAISO_INCIDENT_REPORTING_PROCESS_POLICY.md"

DOCX_OUT = SCRIPT_DIR / "Appraiso_CIS_17.3_Incident_Reporting_Process.docx"
HTML_OUT  = SCRIPT_DIR / "Appraiso_CIS_17.3_Incident_Reporting_Process.html"

META = {
    "title"        : "CIS 17.3 — Incident Reporting Process",
    "subtitle"     : "Appraiso Vehicle Appraisal SaaS Platform | GCP Security Compliance",
    "policy_id"    : "POL-SEC-CIS-17.3",
    "cis_control"  : "CIS Controls v8 — 17.3 (IG1)",
    "org"          : "Appraiso by MSX International (MSXI)",
    "gcp_project"  : "newaiproject-510015",
    "effective"    : "November 18, 2026",
    "next_review"  : "November 2027",
    "owner"        : "Head of Cloud Security",
    "approver"     : "MSXI Data Governance Officer",
    "generated_at" : datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%SZ"),
}

# ---------------------------------------------------------------------------
# Colour palette
# ---------------------------------------------------------------------------
NAVY   = RGBColor(0x00, 0x33, 0x66)   # Appraiso header blue
TEAL   = RGBColor(0x00, 0x73, 0x73)   # accent
GREEN  = RGBColor(0x00, 0x70, 0x00)   # PASS
WHITE  = RGBColor(0xFF, 0xFF, 0xFF)
LGREY  = RGBColor(0xF2, 0xF2, 0xF2)
MGREY  = RGBColor(0xCC, 0xCC, 0xCC)


def set_cell_bg(cell, rgb: RGBColor):
    """Set table cell background colour via XML."""
    tc   = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd  = OxmlElement("w:shd")
    shd.set(qn("w:val"),   "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"),  f"{rgb[0]:02X}{rgb[1]:02X}{rgb[2]:02X}")
    tcPr.append(shd)


def add_heading(doc: Document, text: str, level: int = 1, colour: RGBColor = NAVY):
    h = doc.add_heading(text, level=level)
    h.alignment = WD_ALIGN_PARAGRAPH.LEFT
    for run in h.runs:
        run.font.color.rgb = colour
    return h


def add_kv_table(doc: Document, pairs: list):
    """Add a two-column key-value table."""
    tbl = doc.add_table(rows=len(pairs), cols=2)
    tbl.style = "Table Grid"
    for i, (k, v) in enumerate(pairs):
        row = tbl.rows[i]
        kc = row.cells[0]
        vc = row.cells[1]
        set_cell_bg(kc, LGREY)
        kc.paragraphs[0].add_run(k).bold = True
        vc.paragraphs[0].add_run(str(v))
    tbl.columns[0].width = Inches(2.4)
    tbl.columns[1].width = Inches(4.0)
    doc.add_paragraph()


def csv_to_table(doc: Document, csv_path: Path, header_rgb: RGBColor = NAVY,
                 header_text_rgb: RGBColor = WHITE, max_col_width: float = 1.4):
    """Read a CSV and render it as a Word table."""
    if not csv_path.exists():
        doc.add_paragraph(f"[WARNING] CSV not found: {csv_path.name}")
        return
    with open(csv_path, newline="", encoding="utf-8") as fh:
        reader = list(csv.reader(fh))
    if not reader:
        return
    headers = reader[0]
    rows    = reader[1:]
    tbl = doc.add_table(rows=1 + len(rows), cols=len(headers))
    tbl.style = "Table Grid"
    tbl.alignment = WD_TABLE_ALIGNMENT.LEFT

    # Header row
    hdr_row = tbl.rows[0]
    for j, h_text in enumerate(headers):
        cell = hdr_row.cells[j]
        set_cell_bg(cell, header_rgb)
        run  = cell.paragraphs[0].add_run(h_text)
        run.bold            = True
        run.font.color.rgb  = header_text_rgb
        run.font.size       = Pt(8)

    # Data rows
    for i, data_row in enumerate(rows):
        tbl_row = tbl.rows[i + 1]
        bg = LGREY if i % 2 == 0 else WHITE
        for j, cell_val in enumerate(data_row):
            cell = tbl_row.cells[j]
            set_cell_bg(cell, bg)
            run = cell.paragraphs[0].add_run(cell_val)
            run.font.size = Pt(7.5)
            if cell_val.strip().upper() in ("PASS", "YES"):
                run.font.color.rgb = GREEN
    doc.add_paragraph()


def build_docx():
    doc = Document()

    # Page margins
    for section in doc.sections:
        section.top_margin    = Inches(1)
        section.bottom_margin = Inches(1)
        section.left_margin   = Inches(1.1)
        section.right_margin  = Inches(1.1)

    # ---- Cover / Title ----
    title_para = doc.add_paragraph()
    title_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title_para.add_run(META["title"])
    run.bold           = True
    run.font.size      = Pt(22)
    run.font.color.rgb = NAVY

    sub_para = doc.add_paragraph()
    sub_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    sub_para.add_run(META["subtitle"]).font.size = Pt(12)

    doc.add_paragraph()

    add_kv_table(doc, [
        ("Policy ID",        META["policy_id"]),
        ("CIS Control",      META["cis_control"]),
        ("Organization",     META["org"]),
        ("GCP Project",      META["gcp_project"]),
        ("Effective Date",   META["effective"]),
        ("Next Review",      META["next_review"]),
        ("Policy Owner",     META["owner"]),
        ("Approver",         META["approver"]),
        ("Generated (UTC)",  META["generated_at"]),
    ])

    doc.add_page_break()

    # ---- Section 1: Control Summary ----
    add_heading(doc, "1. Control Summary", 1)
    doc.add_paragraph(
        "CIS Control 17.3 (IG1) requires that every enterprise establish and maintain a documented "
        "process by which any workforce member can report a suspected or confirmed cybersecurity incident. "
        "For Appraiso, this encompasses all events affecting GCP infrastructure (project newaiproject-510015), "
        "managed services (Cloud Run, Cloud SQL, Firebase Auth, Qdrant Vector DB, Secret Manager, GCS), "
        "and third-party integrations (Mailgun, Vertex AI, Document AI)."
    )

    # ---- Section 2: Reportable Events ----
    add_heading(doc, "2. Reportable Security Events", 1)

    add_heading(doc, "2.1 Critical (Tier 1) — Report within 1 Hour", 2, TEAL)
    tier1 = [
        ("Unauthorized GCP Console/API Access",     "IAM audit log anomaly, unknown IP",    "GCP IAM / newaiproject-510015"),
        ("Cloud SQL PII Data Export Anomaly",        "bcp/BULK INSERT by unexpected principal","Cloud SQL MS SQL Server (appraiso-db)"),
        ("Firebase Auth Brute Force / Token Theft",  ">50 failed logins/min per UID",         "Firebase Authentication"),
        ("Qdrant VM Malware / Compromise",           "Unusual I/O, encrypted volumes, C2",    "Qdrant Vector DB VM (NPD/QA/PRD)"),
        ("WIF Token Abuse / Exfiltration",           "OIDC token replayed outside GitHub CI", "WIF Pool: appraiso-msxi-wif"),
        ("Secret Manager Unauthorized Access",       "secretmanager.versions.access anomaly", "GCP Secret Manager (projects/newaiproject-510015/secrets/*)"),
    ]
    tbl = doc.add_table(rows=1 + len(tier1), cols=3)
    tbl.style = "Table Grid"
    for j, h in enumerate(["Event", "Key Indicators", "Asset Involved"]):
        cell = tbl.rows[0].cells[j]
        set_cell_bg(cell, NAVY)
        run = cell.paragraphs[0].add_run(h)
        run.bold = True; run.font.color.rgb = WHITE; run.font.size = Pt(8)
    for i, (ev, ind, asset) in enumerate(tier1):
        row = tbl.rows[i + 1]
        bg = LGREY if i % 2 == 0 else WHITE
        for j, val in enumerate([ev, ind, asset]):
            set_cell_bg(row.cells[j], bg)
            row.cells[j].paragraphs[0].add_run(val).font.size = Pt(7.5)
    doc.add_paragraph()

    add_heading(doc, "2.2 High (Tier 2) — Report within 4 Hours", 2, TEAL)
    tier2 = [
        ("Cloud Run Service Disruption",           "HTTP 5xx >5% / crash-loop restarts",    "appraiso-backend-api Cloud Run"),
        ("GCS Evidence Bucket Deletion/Modify",    "storage.buckets.delete in audit log",   "gs://appraiso-*-evidence buckets"),
        ("DLP Policy Violation",                   "PII detected in non-designated storage","Cloud DLP / all GCS buckets"),
        ("Secret Manager Rotation Failure",        "Rotation job error / secret expiry",     "GCP Secret Manager + Cloud Scheduler"),
    ]
    tbl2 = doc.add_table(rows=1 + len(tier2), cols=3)
    tbl2.style = "Table Grid"
    for j, h in enumerate(["Event", "Key Indicators", "Asset Involved"]):
        cell = tbl2.rows[0].cells[j]
        set_cell_bg(cell, TEAL)
        run = cell.paragraphs[0].add_run(h)
        run.bold = True; run.font.color.rgb = WHITE; run.font.size = Pt(8)
    for i, (ev, ind, asset) in enumerate(tier2):
        row = tbl2.rows[i + 1]
        bg = LGREY if i % 2 == 0 else WHITE
        for j, val in enumerate([ev, ind, asset]):
            set_cell_bg(row.cells[j], bg)
            row.cells[j].paragraphs[0].add_run(val).font.size = Pt(7.5)
    doc.add_paragraph()

    # ---- Section 3: Reporting Channels ----
    add_heading(doc, "3. Reporting Channels", 1)
    add_kv_table(doc, [
        ("Primary (Tier 1 & 2)",   "Microsoft Teams — #security-incidents (Appraiso MSXI workspace)"),
        ("Backup",                 "Email: security@appraiso.msxi.com"),
        ("Emergency",              "Direct call: IR Lead (Head of Cloud Security) → MSXI DGO"),
        ("Regulatory (GDPR/DPDP)","MSXI Legal → Supervisory Authority within 72 hours"),
        ("TISAX",                  "TISAX Assessment Body within breach SLA"),
    ])

    # ---- Section 4: Timeframes ----
    add_heading(doc, "4. Reporting Timeframes", 1)
    tfrows = [
        ("Critical (Tier 1)", "Active breach / confirmed exfiltration",         "< 1 hour",   "IR Lead + MSXI DGO immediately"),
        ("High (Tier 2)",     "Unauthorized access attempt / service disruption","< 4 hours",  "IR Lead within SLA"),
        ("Medium (Tier 3)",   "Suspicious activity / policy violation",          "< 24 hours", "IR Lead at next standup"),
        ("Low",               "Informational anomaly / false positive",           "< 72 hours", "JIRA Security board entry"),
    ]
    tbl3 = doc.add_table(rows=1 + len(tfrows), cols=4)
    tbl3.style = "Table Grid"
    for j, h in enumerate(["Severity", "Trigger", "Report By", "Escalation"]):
        cell = tbl3.rows[0].cells[j]
        set_cell_bg(cell, NAVY)
        run = cell.paragraphs[0].add_run(h)
        run.bold = True; run.font.color.rgb = WHITE; run.font.size = Pt(8)
    for i, row_data in enumerate(tfrows):
        row = tbl3.rows[i + 1]
        bg = LGREY if i % 2 == 0 else WHITE
        for j, val in enumerate(row_data):
            set_cell_bg(row.cells[j], bg)
            row.cells[j].paragraphs[0].add_run(val).font.size = Pt(7.5)
    doc.add_paragraph()

    doc.add_page_break()

    # ---- Section 5: Procedure Matrix ----
    add_heading(doc, "5. Incident Reporting Procedure Matrix", 1)
    doc.add_paragraph(f"Source: {MATRIX_CSV.name}")
    csv_to_table(doc, MATRIX_CSV)

    # ---- Section 6: Auditor Evidence ----
    add_heading(doc, "6. Auditor Evidence Summary", 1)
    doc.add_paragraph(f"Source: {EVIDENCE_CSV.name}")
    csv_to_table(doc, EVIDENCE_CSV)

    # ---- Section 7: Mandatory Escalation ----
    add_heading(doc, "7. Mandatory MSXI DGO Escalation Triggers", 1)
    triggers = [
        "Any incident involving Restricted PII (vehicle owner data, appraisal financial records)",
        "Any incident affecting EU-domiciled data subjects (GDPR-adjacent 72-hour notification)",
        "Any incident affecting India-domiciled data subjects (DPDP Act obligations)",
        "Any incident impacting TISAX certification scope (automotive OEM confidential data)",
        "Any incident involving Secret Manager credentials used by unauthorized party",
        "Any incident where Cloud SQL data was accessed/copied by unauthorized principal",
    ]
    for t in triggers:
        p = doc.add_paragraph(style="List Bullet")
        p.add_run(t)
    doc.add_paragraph()

    # ---- Footer ----
    add_heading(doc, "Document Control", 1)
    add_kv_table(doc, [
        ("Document ID",   META["policy_id"]),
        ("Version",       "1.0"),
        ("Effective",     META["effective"]),
        ("Next Review",   META["next_review"]),
        ("Generated",     META["generated_at"]),
        ("Storage",       "gs://appraiso-prd-evidence/cis17/17.3/"),
    ])

    doc.save(str(DOCX_OUT))
    print(f"[OK] DOCX written: {DOCX_OUT}")


def build_html():
    """Generate a self-contained HTML companion document."""

    def csv_to_html_table(csv_path: Path) -> str:
        if not csv_path.exists():
            return f"<p><em>CSV not found: {csv_path.name}</em></p>"
        with open(csv_path, newline="", encoding="utf-8") as fh:
            reader = list(csv.reader(fh))
        if not reader:
            return ""
        headers = reader[0]
        rows    = reader[1:]
        th_cells = "".join(f"<th>{h}</th>" for h in headers)
        body_rows = ""
        for i, row in enumerate(rows):
            cls = "even" if i % 2 == 0 else "odd"
            tds = "".join(
                f"<td class='pass'>{v}</td>" if v.strip().upper() in ("PASS", "YES")
                else f"<td>{v}</td>"
                for v in row
            )
            body_rows += f"<tr class='{cls}'>{tds}</tr>\n"
        return f"<table><thead><tr>{th_cells}</tr></thead><tbody>{body_rows}</tbody></table>"

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Appraiso CIS 17.3 — Incident Reporting Process</title>
<style>
  body {{ font-family: Segoe UI, Arial, sans-serif; margin: 40px; color: #222; }}
  h1   {{ color: #003366; border-bottom: 2px solid #003366; padding-bottom:4px; }}
  h2   {{ color: #007373; }}
  h3   {{ color: #003366; }}
  table {{ border-collapse: collapse; width: 100%; margin-bottom: 24px; font-size: 12px; }}
  th   {{ background: #003366; color: #fff; padding: 6px 8px; text-align: left; }}
  td   {{ padding: 5px 8px; border: 1px solid #ccc; }}
  tr.even td {{ background: #f5f5f5; }}
  tr.odd  td {{ background: #fff; }}
  td.pass  {{ color: #007000; font-weight: bold; }}
  .meta-table td:first-child {{ font-weight: bold; background: #f0f4f8; width: 200px; }}
  .cover {{ background: #003366; color: #fff; padding: 32px; border-radius: 6px; margin-bottom: 32px; }}
  .cover h1 {{ color: #fff; border-bottom: 1px solid #4488aa; }}
  .cover p  {{ margin: 4px 0; }}
  footer {{ margin-top: 40px; font-size: 11px; color: #666; border-top: 1px solid #ccc; padding-top: 8px; }}
</style>
</head>
<body>

<div class="cover">
  <h1>{META['title']}</h1>
  <p>{META['subtitle']}</p>
  <p><strong>Policy ID:</strong> {META['policy_id']} &nbsp;|&nbsp;
     <strong>CIS:</strong> {META['cis_control']} &nbsp;|&nbsp;
     <strong>Effective:</strong> {META['effective']}</p>
  <p><strong>Owner:</strong> {META['owner']} &nbsp;|&nbsp;
     <strong>Approver:</strong> {META['approver']}</p>
  <p><strong>Generated:</strong> {META['generated_at']}</p>
</div>

<h1>1. Control Summary</h1>
<p>CIS Control 17.3 (IG1) requires a documented enterprise process for incident reporting.
Appraiso operates on GCP (<code>newaiproject-510015</code>) and processes Restricted PII under
GDPR-adjacent, India DPDP Act, and TISAX obligations. All workforce members must report
suspected incidents using the channels and timeframes defined in this document.</p>

<h1>2. Reporting Channels</h1>
<table class="meta-table">
<tr><td>Primary (Tier 1 &amp; 2)</td><td>Microsoft Teams — #security-incidents (Appraiso MSXI workspace)</td></tr>
<tr><td>Backup</td><td>Email: security@appraiso.msxi.com</td></tr>
<tr><td>Emergency</td><td>Direct call: IR Lead → MSXI Data Governance Officer</td></tr>
<tr><td>Regulatory (GDPR/DPDP)</td><td>MSXI Legal → Supervisory Authority within 72 hours</td></tr>
<tr><td>TISAX</td><td>TISAX Assessment Body within breach SLA</td></tr>
</table>

<h1>3. Reporting Timeframes</h1>
<table>
<thead><tr><th>Severity</th><th>Trigger</th><th>Report By</th><th>Escalation</th></tr></thead>
<tbody>
<tr><td>Critical (Tier 1)</td><td>Active breach / confirmed exfiltration</td><td>&lt; 1 hour</td><td>IR Lead + MSXI DGO immediately</td></tr>
<tr class="even"><td>High (Tier 2)</td><td>Unauthorized access / service disruption</td><td>&lt; 4 hours</td><td>IR Lead within SLA</td></tr>
<tr><td>Medium (Tier 3)</td><td>Suspicious activity / policy violation</td><td>&lt; 24 hours</td><td>IR Lead at next standup</td></tr>
<tr class="even"><td>Low</td><td>Informational anomaly / false positive</td><td>&lt; 72 hours</td><td>JIRA Security board</td></tr>
</tbody>
</table>

<h1>4. Incident Reporting Procedure Matrix</h1>
{csv_to_html_table(MATRIX_CSV)}

<h1>5. Auditor Evidence Summary</h1>
{csv_to_html_table(EVIDENCE_CSV)}

<h1>6. Mandatory MSXI DGO Escalation Triggers</h1>
<ul>
  <li>Any incident involving Restricted PII (vehicle owner data, appraisal financial records)</li>
  <li>Any incident affecting EU-domiciled data subjects (GDPR-adjacent 72-hour notification)</li>
  <li>Any incident affecting India-domiciled data subjects (DPDP Act obligations)</li>
  <li>Any incident impacting TISAX certification scope (automotive OEM confidential data)</li>
  <li>Any incident involving Secret Manager credentials used by unauthorized party</li>
  <li>Any incident where Cloud SQL data was accessed/copied by unauthorized principal</li>
</ul>

<footer>
  <strong>{META['policy_id']}</strong> | {META['org']} | Generated: {META['generated_at']} |
  Next Review: {META['next_review']} | Storage: gs://appraiso-prd-evidence/cis17/17.3/
</footer>
</body>
</html>
"""
    HTML_OUT.write_text(html, encoding="utf-8")
    print(f"[OK] HTML written: {HTML_OUT}")


if __name__ == "__main__":
    print(f"Appraiso CIS 17.3 Document Generator")
    print(f"Working directory: {SCRIPT_DIR}")
    build_docx()
    build_html()
    print("Done. Review outputs in the CIS_17.3 folder.")
