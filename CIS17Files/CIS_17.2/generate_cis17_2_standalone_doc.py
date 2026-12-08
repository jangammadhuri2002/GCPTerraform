#!/usr/bin/env python3
"""
generate_cis17_2_standalone_doc.py
===================================
Appraiso CIS Controls v8 - Safeguard 17.2
Incident Contact Directory - Compliance Document Generator

Generates:
  - Appraiso_CIS_17.2_Incident_Contact_Information.docx  (Word)
  - Appraiso_CIS_17.2_Incident_Contact_Information.html  (HTML companion)
"""

import csv
import sys
from datetime import datetime, timezone
from pathlib import Path

try:
    from docx import Document
    from docx.shared import Pt, RGBColor, Inches
    from docx.enum.text import WD_ALIGN_PARAGRAPH
    from docx.oxml.ns import qn
    from docx.oxml import OxmlElement
except ImportError:
    print("[ERROR] python-docx is not installed.")
    sys.exit(1)

SCRIPT_DIR    = Path(__file__).parent.resolve()
CONTACT_CSV   = SCRIPT_DIR / "CIS_17_2_INCIDENT_CONTACT_REGISTER.csv"
EVIDENCE_CSV  = SCRIPT_DIR / "CIS_17_2_AUDITOR_EVIDENCE.csv"
OUTPUT_DOCX   = SCRIPT_DIR / "Appraiso_CIS_17.2_Incident_Contact_Information.docx"
OUTPUT_HTML   = SCRIPT_DIR / "Appraiso_CIS_17.2_Incident_Contact_Information.html"

COMPANY       = "Appraiso (MSX International / MSXI)"
GCP_PROJECT   = "newaiproject-510015"
CONTROL_ID    = "CIS 17.2"
CONTROL_TITLE = "Establish and Maintain Contact Information for Reporting Security Incidents"
POLICY_ID     = "POL-SEC-CIS-17.2"
EFFECTIVE_DATE = "November 18, 2026"
NEXT_REVIEW   = "November 18, 2027"
GENERATED_ON  = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")

BRAND_BLUE    = RGBColor(0x1A, 0x49, 0x7C)
WHITE         = RGBColor(0xFF, 0xFF, 0xFF)
PASS_GREEN    = RGBColor(0x1E, 0x7E, 0x34)

def read_csv(path):
    if not path.exists():
        return []
    with open(path, mode="r", encoding="utf-8-sig") as f:
        return list(csv.DictReader(f))

def set_cell_background(cell, hex_color):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_color)
    tcPr.append(shd)

def build_docx(contacts, evidence):
    doc = Document()
    sections = doc.sections
    for section in sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    title = doc.add_heading(f"{COMPANY}\n{CONTROL_ID}: {CONTROL_TITLE}", level=0)
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER

    meta = doc.add_paragraph()
    meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
    meta.add_run(f"Policy ID: {POLICY_ID}  |  Status: APPROVED & ACTIVE  |  Scope: {GCP_PROJECT}\n")
    meta.add_run(f"Effective Date: {EFFECTIVE_DATE}  |  Next Review: {NEXT_REVIEW}  |  Generated: {GENERATED_ON}")

    doc.add_heading("1. Executive Summary & Purpose", level=1)
    doc.add_paragraph(
        "This official compliance deliverable fulfills CIS Controls v8 Safeguard 17.2 (IG1). "
        "It establishes an authoritative, verified directory of emergency contacts spanning internal cloud platform engineers, "
        "backend developers, client business leads, cloud infrastructure providers, and statutory CSIRTs."
    )

    doc.add_heading("2. Real Technical Custody Model (Cloud Engineering & Developers)", level=1)
    doc.add_paragraph(
        "In Appraiso's lean cloud engineering architecture, database and platform operations are handled collaboratively:\n"
        " - Cloud / DevOps Engineer: Owns Cloud SQL instance infrastructure, Terraform configurations, automated backups, and 7-day PITR.\n"
        " - Backend Application Developer: Owns SQL transaction queries, schema migrations, and API connection pooling.\n"
        " - Head of Cloud Security: Owns IAM database permissions, Secret Manager keys, and Cloud SQL audit logging."
    )

    doc.add_heading("3. Authoritative Incident Contact Directory", level=1)
    if contacts:
        table = doc.add_table(rows=1, cols=5)
        table.style = "Table Grid"
        headers = ["ID", "Role / Position", "Organization", "Contact Details", "Priority Level"]
        hdr_cells = table.rows[0].cells
        for i, h in enumerate(headers):
            hdr_cells[i].text = h
            set_cell_background(hdr_cells[i], "1A497C")
            hdr_cells[i].paragraphs[0].runs[0].font.color.rgb = WHITE
            hdr_cells[i].paragraphs[0].runs[0].font.bold = True

        for c in contacts:
            row = table.add_row().cells
            row[0].text = c.get("Contact_ID", "")
            row[1].text = c.get("Contact_Name_or_Role", "")
            row[2].text = c.get("Organization", "")
            row[3].text = c.get("Contact_Details", "")
            row[4].text = c.get("Priority_Level", "")

    doc.add_heading("4. Auditor Verification Evidence Matrix", level=1)
    if evidence:
        etable = doc.add_table(rows=1, cols=4)
        etable.style = "Table Grid"
        eheaders = ["Requirement", "Control Check", "Status", "Auditor Details"]
        ehdr_cells = etable.rows[0].cells
        for i, h in enumerate(eheaders):
            ehdr_cells[i].text = h
            set_cell_background(ehdr_cells[i], "1A497C")
            ehdr_cells[i].paragraphs[0].runs[0].font.color.rgb = WHITE
            ehdr_cells[i].paragraphs[0].runs[0].font.bold = True

        for e in evidence:
            erow = etable.add_row().cells
            erow[0].text = e.get("CIS_Requirement", "")
            erow[1].text = e.get("Control_Check", "")
            status_text = e.get("Verification_Status", "")
            erow[2].text = status_text
            if status_text == "PASS":
                erow[2].paragraphs[0].runs[0].font.color.rgb = PASS_GREEN
                erow[2].paragraphs[0].runs[0].font.bold = True
            erow[3].text = e.get("Auditor_Proof_Details", "")

    doc.save(str(OUTPUT_DOCX))
    print(f"[OK] Word document saved: {OUTPUT_DOCX}")

def build_html(contacts, evidence):
    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>{COMPANY} - {CONTROL_ID} Deliverable</title>
<style>
  body {{ font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; margin: 40px; color: #222; }}
  h1 {{ color: #1a497c; border-bottom: 2px solid #1a497c; padding-bottom: 8px; }}
  h2 {{ color: #2a6496; margin-top: 30px; }}
  table {{ width: 100%; border-collapse: collapse; margin-top: 15px; font-size: 14px; }}
  th, td {{ border: 1px solid #ddd; padding: 10px; text-align: left; }}
  th {{ background-color: #1a497c; color: white; }}
  tr:nth-child(even) {{ background-color: #f9f9f9; }}
  .pass {{ color: #1e7e34; font-weight: bold; }}
  .meta {{ background: #f0f4f8; padding: 15px; border-left: 4px solid #1a497c; margin-bottom: 25px; }}
</style>
</head>
<body>
<h1>{COMPANY}</h1>
<h2>{CONTROL_ID}: {CONTROL_TITLE}</h2>
<div class="meta">
  <strong>Policy ID:</strong> {POLICY_ID} | <strong>Status:</strong> APPROVED & ACTIVE | <strong>Scope:</strong> {GCP_PROJECT}<br>
  <strong>Effective Date:</strong> {EFFECTIVE_DATE} | <strong>Next Review:</strong> {NEXT_REVIEW} | <strong>Generated:</strong> {GENERATED_ON}
</div>

<h2>1. Executive Summary</h2>
<p>Authoritative contact directory maintained in compliance with CIS Controls v8 Safeguard 17.2 (IG1).</p>

<h2>2. Real Technical Custody Model</h2>
<ul>
  <li><strong>Cloud / DevOps Engineer:</strong> Cloud SQL instance, Terraform IaC, backups, and 7-day PITR.</li>
  <li><strong>Backend Application Developer:</strong> SQL transaction logic, schema migrations, and API connection pooling.</li>
  <li><strong>Head of Cloud Security:</strong> IAM permissions, Secret Manager keys, and audit logging.</li>
</ul>

<h2>3. Authoritative Incident Contact Directory</h2>
<table>
  <tr><th>ID</th><th>Role / Position</th><th>Organization</th><th>Contact Details</th><th>Priority</th></tr>
"""
    for c in contacts:
        html += f"  <tr><td>{c.get('Contact_ID','')}</td><td>{c.get('Contact_Name_or_Role','')}</td><td>{c.get('Organization','')}</td><td>{c.get('Contact_Details','')}</td><td>{c.get('Priority_Level','')}</td></tr>\n"
    
    html += """</table>

<h2>4. Auditor Verification Evidence Matrix</h2>
<table>
  <tr><th>Requirement</th><th>Control Check</th><th>Status</th><th>Auditor Proof Details</th></tr>
"""
    for e in evidence:
        status_cls = "pass" if e.get("Verification_Status") == "PASS" else ""
        html += f"  <tr><td>{e.get('CIS_Requirement','')}</td><td>{e.get('Control_Check','')}</td><td class='{status_cls}'>{e.get('Verification_Status','')}</td><td>{e.get('Auditor_Proof_Details','')}</td></tr>\n"

    html += """</table>
</body>
</html>
"""
    with open(OUTPUT_HTML, mode="w", encoding="utf-8") as f:
        f.write(html)
    print(f"[OK] HTML report saved:    {OUTPUT_HTML}")

def main():
    print(f"Appraiso CIS {CONTROL_ID} Document Generator")
    print("=" * 55)
    contacts = read_csv(CONTACT_CSV)
    evidence = read_csv(EVIDENCE_CSV)
    print(f"[INFO] Contacts loaded : {len(contacts)}")
    print(f"[INFO] Evidence loaded : {len(evidence)}")
    build_docx(contacts, evidence)
    build_html(contacts, evidence)
    print("\n[DONE] Both deliverables generated successfully.")

if __name__ == "__main__":
    main()
