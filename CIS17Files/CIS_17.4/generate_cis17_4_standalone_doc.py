#!/usr/bin/env python3
"""
generate_cis17_4_standalone_doc.py
===================================
Appraiso CIS Controls v8 - Safeguard 17.4
Incident Response Process - Compliance Document Generator

Generates:
  - Appraiso_CIS_17.4_Incident_Response_Process.docx  (Word)
  - Appraiso_CIS_17.4_Incident_Response_Process.html  (HTML companion)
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
LIFECYCLE_CSV = SCRIPT_DIR / "CIS_17_4_IR_PROCESS_LIFECYCLE_MATRIX.csv"
EVIDENCE_CSV  = SCRIPT_DIR / "CIS_17_4_AUDITOR_EVIDENCE.csv"
OUTPUT_DOCX   = SCRIPT_DIR / "Appraiso_CIS_17.4_Incident_Response_Process.docx"
OUTPUT_HTML   = SCRIPT_DIR / "Appraiso_CIS_17.4_Incident_Response_Process.html"

COMPANY       = "Appraiso (MSX International / MSXI)"
GCP_PROJECT   = "newaiproject-510015"
CONTROL_ID    = "CIS 17.4"
CONTROL_TITLE = "Establish and Maintain an Incident Response Process"
POLICY_ID     = "POL-SEC-CIS-17.4"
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

def build_docx(phases, evidence):
    doc = Document()
    for s in doc.sections:
        s.top_margin = Inches(0.8)
        s.bottom_margin = Inches(0.8)
        s.left_margin = Inches(0.8)
        s.right_margin = Inches(0.8)

    title = doc.add_heading(f"{COMPANY}\n{CONTROL_ID}: {CONTROL_TITLE}", level=0)
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER

    meta = doc.add_paragraph()
    meta.alignment = WD_ALIGN_PARAGRAPH.CENTER
    meta.add_run(f"Policy ID: {POLICY_ID}  |  Status: APPROVED & ACTIVE  |  Scope: {GCP_PROJECT}\n")
    meta.add_run(f"Effective Date: {EFFECTIVE_DATE}  |  Next Review: {NEXT_REVIEW}  |  Generated: {GENERATED_ON}")

    doc.add_heading("1. Executive Summary & Purpose", level=1)
    doc.add_paragraph(
        "This official compliance deliverable fulfills CIS Controls v8 Safeguard 17.4 (IG2). "
        "It defines Appraiso's formal 6-phase incident response lifecycle covering roles and responsibilities, "
        "compliance reporting requirements (CERT-In <6h, GDPR <72h, DPDP, TISAX), and structured communication trees."
    )

    doc.add_heading("2. Six-Phase Incident Response Lifecycle Matrix", level=1)
    if phases:
        table = doc.add_table(rows=1, cols=5)
        table.style = "Table Grid"
        headers = ["Phase ID", "Phase Name", "GCP Technical Actions", "Responsible Role", "Target SLA"]
        hdr_cells = table.rows[0].cells
        for i, h in enumerate(headers):
            hdr_cells[i].text = h
            set_cell_background(hdr_cells[i], "1A497C")
            hdr_cells[i].paragraphs[0].runs[0].font.color.rgb = WHITE
            hdr_cells[i].paragraphs[0].runs[0].font.bold = True

        for p in phases:
            row = table.add_row().cells
            row[0].text = p.get("Phase_ID", "")
            row[1].text = p.get("Phase_Name", "")
            row[2].text = p.get("Appraiso_GCP_Actions", "")
            row[3].text = p.get("Responsible_Role", "")
            row[4].text = p.get("Time_Target", "")

    doc.add_heading("3. Statutory Compliance Notification Mandates", level=1)
    doc.add_paragraph(
        "Appraiso strictly enforces mandatory reporting timelines across legal jurisdictions:\n"
        " - CERT-In (India CSIRT): Mandatory notice within 6 hours of cyber incident discovery.\n"
        " - GDPR (European Operations): Mandatory notice within 72 hours of confirmed PII breach.\n"
        " - India DPDP Act (2023): Notice without delay to the Data Protection Board and impacted data principals.\n"
        " - Cyber Insurance Carrier: Notice within 24 hours to activate breach coaches and forensic retainers."
    )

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

def build_html(phases, evidence):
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
<p>Formal incident response process and technical lifecycle maintained in compliance with CIS Controls v8 Safeguard 17.4 (IG2).</p>

<h2>2. Six-Phase Incident Response Lifecycle Matrix</h2>
<table>
  <tr><th>Phase ID</th><th>Phase Name</th><th>GCP Technical Actions</th><th>Responsible Role</th><th>Target SLA</th></tr>
"""
    for p in phases:
        html += f"  <tr><td>{p.get('Phase_ID','')}</td><td>{p.get('Phase_Name','')}</td><td>{p.get('Appraiso_GCP_Actions','')}</td><td>{p.get('Responsible_Role','')}</td><td>{p.get('Time_Target','')}</td></tr>\n"
    
    html += """</table>

<h2>3. Statutory Compliance Notification Mandates</h2>
<ul>
  <li><strong>CERT-In (India CSIRT):</strong> Mandatory report within 6 hours.</li>
  <li><strong>GDPR (European Operations):</strong> Mandatory notice within 72 hours of confirmed PII breach.</li>
  <li><strong>India DPDP Act (2023):</strong> Notice without delay to Data Protection Board.</li>
  <li><strong>Cyber Insurance Carrier:</strong> Notice within 24 hours.</li>
</ul>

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
    phases   = read_csv(LIFECYCLE_CSV)
    evidence = read_csv(EVIDENCE_CSV)
    print(f"[INFO] Lifecycle phases loaded : {len(phases)}")
    print(f"[INFO] Evidence checks loaded  : {len(evidence)}")
    build_docx(phases, evidence)
    build_html(phases, evidence)
    print("\n[DONE] Both deliverables generated successfully.")

if __name__ == "__main__":
    main()
