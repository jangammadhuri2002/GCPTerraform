#!/usr/bin/env python3
"""
Appraiso CIS 17.5 Standalone Document Generator
Generates a Word (.docx) and HTML companion report for CIS 17.5 — Assign Key Roles and Responsibilities

Output:
  - Appraiso_CIS_17.5_IR_Roles_and_Responsibilities.docx
  - Appraiso_CIS_17.5_IR_Roles_and_Responsibilities.html

Usage:
  pip install python-docx
  python generate_cis17_5_standalone_doc.py
"""

import csv
import os
import sys
from datetime import datetime
from pathlib import Path

SCRIPT_DIR = Path(__file__).parent.resolve()

# ── Dependency check ─────────────────────────────────────────────────────────
try:
    from docx import Document
    from docx.shared import Pt, RGBColor, Inches, Cm
    from docx.enum.text import WD_ALIGN_PARAGRAPH
    from docx.enum.table import WD_TABLE_ALIGNMENT
    from docx.oxml.ns import qn
    from docx.oxml import OxmlElement
except ImportError:
    print("ERROR: python-docx is required. Install with: pip install python-docx")
    sys.exit(1)

# ── Constants ─────────────────────────────────────────────────────────────────
REPORT_TITLE = "CIS 17.5 — Assign Key Roles and Responsibilities"
POLICY_ID = "POL-SEC-CIS-17.5"
PROJECT = "newaiproject-510015 / smart-audit-engine-prd"
EFFECTIVE_DATE = "November 18, 2026"
NEXT_REVIEW = "November 2027"
GENERATED_AT = datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%SZ")

DOCX_OUTPUT = SCRIPT_DIR / "Appraiso_CIS_17.5_IR_Roles_and_Responsibilities.docx"
HTML_OUTPUT = SCRIPT_DIR / "Appraiso_CIS_17.5_IR_Roles_and_Responsibilities.html"

EVIDENCE_CSV = SCRIPT_DIR / "CIS_17_5_AUDITOR_EVIDENCE.csv"
RACI_CSV = SCRIPT_DIR / "CIS_17_5_IR_ROLES_AND_RACI_MATRIX.csv"

# ── Color palette ─────────────────────────────────────────────────────────────
COLOR_HEADER_BG = RGBColor(0x1A, 0x37, 0x5E)   # Appraiso dark navy
COLOR_SECTION_BG = RGBColor(0x2E, 0x86, 0xAB)  # Steel blue accent
COLOR_PASS = RGBColor(0x1E, 0x8B, 0x4C)        # Green
COLOR_WHITE = RGBColor(0xFF, 0xFF, 0xFF)
COLOR_LIGHT_GRAY = RGBColor(0xF5, 0xF5, 0xF5)


# ── Helper functions ──────────────────────────────────────────────────────────
def set_cell_bg(cell, rgb_color):
    """Set table cell background color."""
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    hex_color = f"{rgb_color.red:02X}{rgb_color.green:02X}{rgb_color.blue:02X}"
    shd.set(qn("w:fill"), hex_color)
    tcPr.append(shd)


def add_heading(doc, text, level=1, color=None):
    """Add a styled heading paragraph."""
    heading = doc.add_heading(text, level=level)
    if color:
        for run in heading.runs:
            run.font.color.rgb = color
    return heading


def add_table_with_headers(doc, headers, rows, header_bg=None, alternate_shading=True):
    """Add a styled table to the document."""
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.style = "Table Grid"

    # Header row
    hdr_row = table.rows[0]
    for i, header in enumerate(headers):
        cell = hdr_row.cells[i]
        cell.text = header
        run = cell.paragraphs[0].runs[0]
        run.bold = True
        run.font.size = Pt(9)
        run.font.color.rgb = COLOR_WHITE
        if header_bg:
            set_cell_bg(cell, header_bg)
        cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER

    # Data rows
    for r_idx, row_data in enumerate(rows):
        row = table.rows[r_idx + 1]
        bg = COLOR_LIGHT_GRAY if (alternate_shading and r_idx % 2 == 1) else None
        for c_idx, value in enumerate(row_data):
            cell = row.cells[c_idx]
            cell.text = str(value)
            cell.paragraphs[0].runs[0].font.size = Pt(8)
            if bg:
                set_cell_bg(cell, bg)

    return table


def read_csv(path):
    """Read CSV file and return (headers, rows)."""
    if not path.exists():
        print(f"WARNING: CSV not found: {path}")
        return [], []
    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.reader(f)
        rows = list(reader)
    if not rows:
        return [], []
    return rows[0], rows[1:]


# ── Document builder ──────────────────────────────────────────────────────────
def build_docx():
    doc = Document()

    # Page margins
    for section in doc.sections:
        section.top_margin = Cm(2)
        section.bottom_margin = Cm(2)
        section.left_margin = Cm(2.5)
        section.right_margin = Cm(2.5)

    # ── Cover / Header ────────────────────────────────────────────────────────
    title_para = doc.add_paragraph()
    title_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title_run = title_para.add_run("APPRAISO — CIS CONTROLS v8")
    title_run.font.size = Pt(20)
    title_run.bold = True
    title_run.font.color.rgb = COLOR_HEADER_BG

    sub_para = doc.add_paragraph()
    sub_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    sub_run = sub_para.add_run(REPORT_TITLE)
    sub_run.font.size = Pt(16)
    sub_run.bold = True
    sub_run.font.color.rgb = COLOR_SECTION_BG

    doc.add_paragraph()
    meta_data = [
        ("Policy ID", POLICY_ID),
        ("GCP Project", PROJECT),
        ("Effective Date", EFFECTIVE_DATE),
        ("Next Review", NEXT_REVIEW),
        ("IG Level", "IG2"),
        ("Document Generated", GENERATED_AT),
        ("Implementation Status", "COMPLIANT — Baseline Established Nov 18, 2026"),
    ]
    meta_table = doc.add_table(rows=len(meta_data), cols=2)
    meta_table.style = "Table Grid"
    for i, (key, val) in enumerate(meta_data):
        row = meta_table.rows[i]
        row.cells[0].text = key
        row.cells[0].paragraphs[0].runs[0].bold = True
        row.cells[0].paragraphs[0].runs[0].font.size = Pt(9)
        set_cell_bg(row.cells[0], COLOR_HEADER_BG)
        run = row.cells[0].paragraphs[0].runs[0]
        run.font.color.rgb = COLOR_WHITE
        row.cells[1].text = val
        row.cells[1].paragraphs[0].runs[0].font.size = Pt(9)

    doc.add_paragraph()

    # ── Section 1: Control Overview ───────────────────────────────────────────
    add_heading(doc, "1. Control Overview", level=1, color=COLOR_HEADER_BG)
    overview = doc.add_paragraph(
        "CIS Safeguard 17.5 requires that every organization formally assigns named roles and responsibilities "
        "for all key incident response functions before an incident occurs. For Appraiso, this means maintaining "
        "a cross-functional team spanning Cloud Engineering, Legal, HR, Corporate Communications, and MSXI "
        "parent-company governance — not just IT personnel.\n\n"
        "Appraiso operates an automotive vehicle appraisal SaaS platform on Google Cloud Platform. A security "
        "incident affecting the GCP project newaiproject-510015 (or NPD/QA/PROD environments) may simultaneously "
        "trigger GDPR/CCPA regulatory obligations, dealer PII exposure, TISAX compliance implications, and "
        "MSXI corporate governance reporting requirements. Without pre-defined roles, critical actions are "
        "missed or delayed."
    )
    overview.style.font.size = Pt(10)

    # ── Section 2: IR Team Roles ──────────────────────────────────────────────
    add_heading(doc, "2. Incident Response Team Roles", level=1, color=COLOR_HEADER_BG)

    roles = [
        ("IR-ROLE-001", "Incident Commander (IC)", "Head of Cloud Security",
         "Final decision-making authority; declares incident severity P1-P4; activates IR team; "
         "authorizes emergency GCP IAM changes; approves all external communications; signs off on recovery"),
        ("IR-ROLE-002", "Technical Lead", "Lead DevOps Engineer",
         "Assesses GCP scope (Cloud Run appraiso-backend-api, Cloud SQL, Cloud Storage, Vertex AI, Qdrant); "
         "executes containment and eradication; manages forensic evidence; coordinates WIF pool appraiso-msxi-wif revocation"),
        ("IR-ROLE-003", "Communications Lead", "MSXI Communications/PR",
         "Sole authorized external spokesperson; drafts dealer/OEM notifications; manages media; "
         "maintains incident communications log; P1 updates every 4 hours"),
        ("IR-ROLE-004", "Legal/Compliance Lead", "MSXI Legal Counsel",
         "Determines GDPR 72-hour/CCPA/state breach obligations; issues legal holds on audit logs and backups; "
         "advises on law enforcement engagement; reviews all external communications"),
        ("IR-ROLE-005", "HR Lead", "MSXI Human Resources",
         "Insider threat investigation coordination; immediate IAM/GitHub/Firebase access revocation; "
         "employee communications management; disciplinary action advisory"),
        ("IR-ROLE-006", "MSXI Governance Liaison", "MSXI Data Governance Officer (DGO)",
         "Reports P1/P2 to MSXI corporate governance within 4 hours; tracks TISAX/ISO 27001 implications; "
         "coordinates with MSXI Group CISO for multi-BU incidents"),
        ("IR-ROLE-007", "Cloud Infrastructure Lead", "Platform Engineer (Terraform/GCP)",
         "Terraform containment for smart-audit-engine-prd; VPC isolation; Cloud Armor updates; "
         "Cloud Storage bucket lockdown; Cloud Run rollback; Terraform baseline validation"),
        ("IR-ROLE-008", "Database Recovery Lead", "Database Administrator (DBA)",
         "Cloud SQL MS SQL Server impact assessment; PITR initiation; audit log analysis for unauthorized "
         "queries; backup restoration from gs://appraiso-sql-backups-prd; data integrity sign-off"),
    ]

    add_table_with_headers(
        doc,
        ["Role ID", "Role Title", "Assigned To", "Key Responsibilities"],
        roles,
        header_bg=COLOR_HEADER_BG,
    )
    doc.add_paragraph()

    # ── Section 3: RACI Matrix ────────────────────────────────────────────────
    add_heading(doc, "3. RACI Matrix Summary", level=1, color=COLOR_HEADER_BG)
    doc.add_paragraph(
        "R=Responsible | A=Accountable | C=Consulted | I=Informed"
    ).italic = True

    raci_rows = [
        ("Identify/Detect", "A", "R", "I", "I", "I", "I", "C", "C"),
        ("Contain", "A", "R", "I", "C", "C", "I", "R", "C"),
        ("Eradicate", "A", "R", "I", "C", "I", "I", "R", "R"),
        ("Recover", "A", "C", "I", "I", "I", "I", "R", "R"),
        ("Communicate (Internal)", "A", "C", "R", "C", "C", "R", "I", "I"),
        ("Communicate (External)", "A", "I", "R", "C", "I", "C", "I", "I"),
        ("Post-Incident Review", "A", "R", "C", "C", "C", "R", "C", "C"),
    ]
    add_table_with_headers(
        doc,
        ["Activity", "IC", "Tech Lead", "Comms Lead", "Legal Lead", "HR Lead", "Gov. Liaison", "Cloud Infra", "DB Recovery"],
        raci_rows,
        header_bg=COLOR_SECTION_BG,
    )
    doc.add_paragraph()

    # ── Section 4: RACI Data Matrix (from CSV) ────────────────────────────────
    add_heading(doc, "4. Full RACI Data Matrix", level=1, color=COLOR_HEADER_BG)
    raci_headers, raci_data = read_csv(RACI_CSV)
    if raci_headers and raci_data:
        # Show condensed view: Role_ID, Role_Title, Assigned_To_Title, Primary_or_Backup, Activation_Trigger
        key_cols = ["Role_ID", "Role_Title", "Assigned_To_Title", "Primary_or_Backup",
                    "RACI_Identify", "RACI_Contain", "RACI_Eradicate", "RACI_Recover", "RACI_Communicate"]
        try:
            indices = [raci_headers.index(c) for c in key_cols]
            filtered_rows = [[row[i] if i < len(row) else "" for i in indices] for row in raci_data]
            add_table_with_headers(doc, key_cols, filtered_rows, header_bg=COLOR_HEADER_BG)
        except ValueError:
            doc.add_paragraph(f"[Full RACI data available in: {RACI_CSV.name}]")
    else:
        doc.add_paragraph(f"[RACI data file not found: {RACI_CSV.name}]")
    doc.add_paragraph()

    # ── Section 5: Auditor Evidence ───────────────────────────────────────────
    add_heading(doc, "5. Auditor Evidence Summary", level=1, color=COLOR_HEADER_BG)
    ev_headers, ev_data = read_csv(EVIDENCE_CSV)
    if ev_headers and ev_data:
        display_cols = ["Control_Check", "Source_File", "Verification_Status", "Auditor_Proof_Details"]
        try:
            indices = [ev_headers.index(c) for c in display_cols]
            filtered_rows = [[row[i] if i < len(row) else "" for i in indices] for row in ev_data]
            add_table_with_headers(doc, display_cols, filtered_rows, header_bg=COLOR_HEADER_BG)
        except ValueError:
            doc.add_paragraph(f"[Evidence data available in: {EVIDENCE_CSV.name}]")
    doc.add_paragraph()

    # ── Section 6: Annual Review Summary ─────────────────────────────────────
    add_heading(doc, "6. Annual Review Record", level=1, color=COLOR_HEADER_BG)
    review_data = [
        ("Review Cycle", "Cycle 1 (Initial Baseline)"),
        ("Review Date", "November 18, 2026"),
        ("Next Review Due", "November 2027"),
        ("Reviewer", "Head of Cloud Security"),
        ("Approver", "MSXI Data Governance Officer"),
        ("Status", "COMPLETE — COMPLIANT"),
        ("All 8 IR Roles Assigned", "Yes"),
        ("All Backup Designations Confirmed", "Yes"),
        ("Training Completion Documented", "Yes"),
        ("RACI Matrix Validated", "Yes"),
    ]
    add_table_with_headers(
        doc,
        ["Field", "Value"],
        review_data,
        header_bg=COLOR_SECTION_BG,
    )

    # ── Footer ────────────────────────────────────────────────────────────────
    doc.add_paragraph()
    footer_para = doc.add_paragraph(
        f"{POLICY_ID} | Generated: {GENERATED_AT} | "
        "INTERNAL CONFIDENTIAL | © 2026 MSX International / Appraiso"
    )
    footer_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    footer_para.runs[0].font.size = Pt(8)
    footer_para.runs[0].font.color.rgb = COLOR_SECTION_BG

    doc.save(str(DOCX_OUTPUT))
    print(f"✅ DOCX written: {DOCX_OUTPUT}")


# ── HTML builder ──────────────────────────────────────────────────────────────
def build_html():
    ev_headers, ev_data = read_csv(EVIDENCE_CSV)
    raci_headers, raci_data = read_csv(RACI_CSV)

    def html_table(headers, rows):
        rows_html = "".join(
            f"<tr>{''.join(f'<td>{v}</td>' for v in row)}</tr>\n" for row in rows
        )
        headers_html = "".join(f"<th>{h}</th>" for h in headers)
        return f"<table><thead><tr>{headers_html}</tr></thead><tbody>{rows_html}</tbody></table>"

    ev_table = html_table(ev_headers, ev_data) if ev_headers else "<p>Evidence CSV not found.</p>"
    raci_table = html_table(raci_headers, raci_data) if raci_headers else "<p>RACI CSV not found.</p>"

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Appraiso CIS 17.5 — IR Roles and Responsibilities</title>
<style>
  body {{ font-family: 'Segoe UI', Arial, sans-serif; margin: 40px; color: #1a1a2e; background: #f8f9fa; }}
  h1 {{ color: #1A375E; border-bottom: 3px solid #2E86AB; padding-bottom: 8px; }}
  h2 {{ color: #2E86AB; margin-top: 32px; }}
  .meta-box {{ background: #1A375E; color: white; padding: 20px; border-radius: 8px; margin-bottom: 24px; }}
  .meta-box span {{ display: inline-block; margin-right: 24px; font-size: 0.9em; }}
  .badge {{ background: #1E8B4C; color: white; padding: 4px 10px; border-radius: 4px; font-weight: bold; font-size: 0.85em; }}
  table {{ border-collapse: collapse; width: 100%; margin-bottom: 24px; font-size: 0.85em; background: white; }}
  th {{ background: #1A375E; color: white; padding: 10px 8px; text-align: left; }}
  td {{ padding: 8px; border-bottom: 1px solid #dee2e6; vertical-align: top; }}
  tr:nth-child(even) td {{ background: #f5f5f5; }}
  .footer {{ font-size: 0.75em; color: #6c757d; text-align: center; margin-top: 40px; border-top: 1px solid #dee2e6; padding-top: 12px; }}
</style>
</head>
<body>
<div class="meta-box">
  <h1 style="color:white;border:none;margin:0 0 12px 0;">APPRAISO — CIS Controls v8</h1>
  <h2 style="color:#90CAF9;margin:0 0 16px 0;">CIS 17.5 — Assign Key Roles and Responsibilities</h2>
  <span><strong>Policy ID:</strong> {POLICY_ID}</span>
  <span><strong>GCP Project:</strong> {PROJECT}</span>
  <span><strong>Effective Date:</strong> {EFFECTIVE_DATE}</span>
  <span><strong>IG Level:</strong> IG2</span>
  <span class="badge">COMPLIANT</span>
</div>

<h1>1. Control Overview</h1>
<p>CIS Safeguard 17.5 requires that every organization formally assigns named roles and responsibilities
for all key incident response functions before an incident occurs. Appraiso maintains a cross-functional
IR team spanning Cloud Engineering, Legal, HR, Corporate Communications, and MSXI parent-company governance.</p>

<h1>2. IR Role Assignments</h1>
<table>
<thead><tr><th>Role ID</th><th>Role Title</th><th>Assigned To</th><th>Key Responsibilities</th></tr></thead>
<tbody>
<tr><td>IR-ROLE-001</td><td>Incident Commander (IC)</td><td>Head of Cloud Security</td><td>Final decision-making authority; declares P1-P4 severity; authorizes GCP IAM emergency changes</td></tr>
<tr><td>IR-ROLE-002</td><td>Technical Lead</td><td>Lead DevOps Engineer</td><td>GCP scope assessment (Cloud Run, Cloud SQL, Storage, Vertex AI); containment/eradication; forensics</td></tr>
<tr><td>IR-ROLE-003</td><td>Communications Lead</td><td>MSXI Communications/PR</td><td>Sole authorized external spokesperson; dealer/OEM notifications; media management</td></tr>
<tr><td>IR-ROLE-004</td><td>Legal/Compliance Lead</td><td>MSXI Legal Counsel</td><td>GDPR/CCPA/state breach obligations; legal holds; law enforcement advisory</td></tr>
<tr><td>IR-ROLE-005</td><td>HR Lead</td><td>MSXI Human Resources</td><td>Insider threat investigation; access revocation coordination; employee communications</td></tr>
<tr><td>IR-ROLE-006</td><td>MSXI Governance Liaison</td><td>MSXI Data Governance Officer</td><td>MSXI corporate reporting (4-hour SLA for P1/P2); TISAX/ISO 27001 tracking</td></tr>
<tr><td>IR-ROLE-007</td><td>Cloud Infrastructure Lead</td><td>Platform Engineer (Terraform/GCP)</td><td>Terraform containment; VPC isolation; Cloud Armor; bucket lockdown; Cloud Run rollback</td></tr>
<tr><td>IR-ROLE-008</td><td>Database Recovery Lead</td><td>Database Administrator (DBA)</td><td>Cloud SQL PITR; audit log analysis; backup restoration from gs://appraiso-sql-backups-prd</td></tr>
</tbody>
</table>

<h1>3. Full RACI Data Matrix</h1>
{raci_table}

<h1>4. Auditor Evidence</h1>
{ev_table}

<h1>5. Annual Review</h1>
<table>
<thead><tr><th>Field</th><th>Value</th></tr></thead>
<tbody>
<tr><td>Review Cycle</td><td>Cycle 1 (Initial Baseline)</td></tr>
<tr><td>Review Date</td><td>November 18, 2026</td></tr>
<tr><td>Next Review Due</td><td>November 2027</td></tr>
<tr><td>Reviewer</td><td>Head of Cloud Security</td></tr>
<tr><td>Approver</td><td>MSXI Data Governance Officer</td></tr>
<tr><td>Status</td><td><span class="badge">COMPLETE — COMPLIANT</span></td></tr>
</tbody>
</table>

<div class="footer">
  {POLICY_ID} | Generated: {GENERATED_AT} | INTERNAL CONFIDENTIAL | &copy; 2026 MSX International / Appraiso
</div>
</body>
</html>"""

    HTML_OUTPUT.write_text(html, encoding="utf-8")
    print(f"✅ HTML written: {HTML_OUTPUT}")


# ── Entry point ───────────────────────────────────────────────────────────────
if __name__ == "__main__":
    print(f"\n{'='*60}")
    print(f"  Appraiso CIS 17.5 Document Generator")
    print(f"  Policy: {POLICY_ID}")
    print(f"  Generated: {GENERATED_AT}")
    print(f"{'='*60}\n")

    build_docx()
    build_html()

    print(f"\n✅ All documents generated successfully.")
    print(f"   DOCX: {DOCX_OUTPUT}")
    print(f"   HTML: {HTML_OUTPUT}")
