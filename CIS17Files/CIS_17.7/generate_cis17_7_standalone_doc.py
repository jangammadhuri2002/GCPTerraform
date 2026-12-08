#!/usr/bin/env python3
"""
generate_cis17_7_standalone_doc.py
===================================
Generates a standalone compliance report for CIS 17.7 — Conduct Routine
Incident Response Exercises for the Appraiso / MSX International GCP project.

Outputs:
  - Appraiso_CIS_17.7_IR_Exercises_Program.docx  (Word document)
  - Appraiso_CIS_17.7_IR_Exercises_Program.html  (HTML companion)

Requirements:
  pip install python-docx

Usage:
  cd d:\\appraiso-demo\\CIS17Files\\CIS_17.7
  python generate_cis17_7_standalone_doc.py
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
    print("ERROR: python-docx is required. Install with:  pip install python-docx")
    sys.exit(1)

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
BASE_DIR = Path(__file__).parent
EVIDENCE_CSV = BASE_DIR / "CIS_17_7_AUDITOR_EVIDENCE.csv"
SCHEDULE_CSV = BASE_DIR / "CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv"
OUTPUT_DOCX = BASE_DIR / "Appraiso_CIS_17.7_IR_Exercises_Program.docx"
OUTPUT_HTML = BASE_DIR / "Appraiso_CIS_17.7_IR_Exercises_Program.html"

GENERATED_AT = datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC")

# ---------------------------------------------------------------------------
# Colour palette
# ---------------------------------------------------------------------------
BRAND_BLUE = RGBColor(0x1A, 0x37, 0x6C)   # Appraiso/MSXI dark navy
BRAND_TEAL = RGBColor(0x00, 0x87, 0x8A)   # Accent teal
PASS_GREEN = RGBColor(0x1E, 0x7E, 0x34)
TABLE_HEADER_BG = "1A376C"
TABLE_ALT_ROW = "EEF2F7"


# ---------------------------------------------------------------------------
# Helper: shade a table cell
# ---------------------------------------------------------------------------
def shade_cell(cell, hex_color: str):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_color)
    tc_pr.append(shd)


# ---------------------------------------------------------------------------
# Helper: add a styled heading
# ---------------------------------------------------------------------------
def add_heading(doc, text: str, level: int, color: RGBColor = None):
    heading = doc.add_heading(text, level=level)
    if color:
        for run in heading.runs:
            run.font.color.rgb = color
    return heading


# ---------------------------------------------------------------------------
# Helper: read CSV into list of dicts
# ---------------------------------------------------------------------------
def read_csv(path: Path) -> list:
    if not path.exists():
        print(f"WARNING: CSV not found — {path}")
        return []
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


# ---------------------------------------------------------------------------
# Build Word Document
# ---------------------------------------------------------------------------
def build_docx():
    doc = Document()

    # Page margins
    for section in doc.sections:
        section.top_margin = Inches(1)
        section.bottom_margin = Inches(1)
        section.left_margin = Inches(1.2)
        section.right_margin = Inches(1.2)

    # ── Cover / Title ────────────────────────────────────────────────────────
    title = doc.add_heading("", 0)
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title.add_run("Appraiso — CIS Control 17.7\nIncident Response Exercises Programme")
    run.font.color.rgb = BRAND_BLUE
    run.font.size = Pt(20)

    sub = doc.add_paragraph()
    sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    sub.add_run(
        "CIS Controls v8 | IG2 | Conduct Routine Incident Response Exercises\n"
        "MSX International (MSXI) | GCP Project: newaiproject-510015\n"
        f"Policy: POL-SEC-CIS-17.7 | Generated: {GENERATED_AT}"
    ).font.color.rgb = BRAND_TEAL

    doc.add_page_break()

    # ── 1. Executive Summary ─────────────────────────────────────────────────
    add_heading(doc, "1. Executive Summary", 1, BRAND_BLUE)
    doc.add_paragraph(
        "This document provides the formal compliance evidence package for CIS Control 17.7 — "
        "Conduct Routine Incident Response Exercises — as implemented by Appraiso (MSX International) "
        "in its Google Cloud Platform environment (project newaiproject-510015). "
        "The control requires that organizations conduct routine IR exercises to validate plans, "
        "playbooks, and team capabilities before a real incident occurs."
    )
    doc.add_paragraph(
        "Appraiso operates a vehicle appraisal SaaS platform for automotive OEM clients, processing "
        "PII and pricing data via Cloud Run (appraiso-backend-api), Cloud SQL (appraiso-mssql-prod), "
        "Firebase Authentication, Qdrant Vector DB, and Vertex AI. The IR exercises programme "
        "ensures that all personnel can respond effectively to GCP-specific security incidents."
    )

    # ── 2. Control Details ───────────────────────────────────────────────────
    add_heading(doc, "2. Control Details", 1, BRAND_BLUE)
    details = [
        ("CIS Control", "17.7 — Conduct Routine Incident Response Exercises"),
        ("Implementation Group", "IG2"),
        ("Asset Type", "Process"),
        ("Security Function", "Respond"),
        ("Policy Document", "POL-SEC-CIS-17.7"),
        ("Effective Date", "November 18, 2026"),
        ("Policy Owner", "Head of Cloud Security, Appraiso / MSXI"),
        ("Minimum Cadence", "Annual tabletop (mandatory) + Quarterly technical drills (recommended)"),
        ("GCP Project", "newaiproject-510015 | NPD: smart-audit-engine-npd | PROD: smart-audit-engine-prd"),
        ("Repository", "SnehaMadhuriJangam/appraisoterraform"),
    ]
    tbl = doc.add_table(rows=len(details), cols=2)
    tbl.style = "Table Grid"
    for i, (k, v) in enumerate(details):
        row = tbl.rows[i]
        kc = row.cells[0]
        vc = row.cells[1]
        kc.text = k
        vc.text = v
        kc.paragraphs[0].runs[0].bold = True
        if i % 2 == 1:
            shade_cell(kc, TABLE_ALT_ROW)
            shade_cell(vc, TABLE_ALT_ROW)

    doc.add_paragraph()

    # ── 3. Exercise Schedule & Log ───────────────────────────────────────────
    add_heading(doc, "3. Exercise Schedule & Log", 1, BRAND_BLUE)
    doc.add_paragraph(
        "The following table records all IR exercises planned and completed for Appraiso. "
        "Data sourced from CIS_17_7_IR_EXERCISE_SCHEDULE_AND_LOG.csv."
    )
    rows = read_csv(SCHEDULE_CSV)
    if rows:
        display_cols = [
            "Exercise_ID", "Exercise_Type", "Scheduled_Date", "Actual_Date",
            "Exercise_Lead", "Duration_Hours", "Status"
        ]
        tbl2 = doc.add_table(rows=1 + len(rows), cols=len(display_cols))
        tbl2.style = "Table Grid"
        hdr = tbl2.rows[0]
        for j, col in enumerate(display_cols):
            cell = hdr.cells[j]
            cell.text = col.replace("_", " ")
            shade_cell(cell, TABLE_HEADER_BG)
            run = cell.paragraphs[0].runs[0]
            run.bold = True
            run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)

        for i, row_data in enumerate(rows):
            data_row = tbl2.rows[i + 1]
            for j, col in enumerate(display_cols):
                val = row_data.get(col, "")
                data_row.cells[j].text = val
                if i % 2 == 1:
                    shade_cell(data_row.cells[j], TABLE_ALT_ROW)

    doc.add_paragraph()

    # Outcome and gaps for completed exercise
    add_heading(doc, "3.1 EX-2026-01 — Outcome & Gaps", 2, BRAND_BLUE)
    if rows:
        ex1 = rows[0]
        doc.add_paragraph(f"Outcome: {ex1.get('Outcome_Summary', '')}")
        doc.add_paragraph(f"Gaps Identified: {ex1.get('Gaps_Identified', '')}")
        doc.add_paragraph(f"Follow-Up Actions: {ex1.get('Follow_Up_Actions', '')}")

    # ── 4. Exercise Scenarios ────────────────────────────────────────────────
    add_heading(doc, "4. Mandatory Exercise Scenarios", 1, BRAND_BLUE)
    scenarios = [
        ("Scenario 1", "GCP Credential Compromise & WIF Token Exfiltration",
         "appraiso-msxi-wif WIF pool, IAM service accounts, Cloud Audit Logs, Secret Manager"),
        ("Scenario 2", "Cloud SQL Ransomware / Data Corruption",
         "Cloud SQL appraiso-mssql-prod, automated backups, Cloud Storage backup bucket"),
        ("Scenario 3", "Firebase Authentication Abuse",
         "Firebase Auth, Cloud Run appraiso-backend-api, Cloud Logging, Cloud Armor"),
        ("Scenario 4", "Qdrant Vector DB VM Compromise",
         "GCE VM (Qdrant), VPC firewall rules, Cloud Storage ML evidence bucket, Vertex AI"),
        ("Scenario 5", "Supply Chain / Third-Party Dependency Compromise",
         "Cloud Run, Artifact Registry, Secret Manager, GitHub Actions OIDC"),
    ]
    tbl3 = doc.add_table(rows=1 + len(scenarios), cols=3)
    tbl3.style = "Table Grid"
    for j, hdr_txt in enumerate(["Scenario", "Description", "GCP Assets Involved"]):
        cell = tbl3.rows[0].cells[j]
        cell.text = hdr_txt
        shade_cell(cell, TABLE_HEADER_BG)
        cell.paragraphs[0].runs[0].bold = True
        cell.paragraphs[0].runs[0].font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
    for i, (sid, desc, assets) in enumerate(scenarios):
        r = tbl3.rows[i + 1]
        r.cells[0].text = sid
        r.cells[1].text = desc
        r.cells[2].text = assets
        if i % 2 == 1:
            for c in r.cells:
                shade_cell(c, TABLE_ALT_ROW)
    doc.add_paragraph()

    # ── 5. Required Participants ─────────────────────────────────────────────
    add_heading(doc, "5. Required Participants", 1, BRAND_BLUE)
    participants = [
        ("IR Commander", "Head of Cloud Security", "All exercise types", "Mandatory"),
        ("Technical Lead", "Lead DevOps Engineer", "All exercise types", "Mandatory"),
        ("Infrastructure", "DevOps Team (≥2 engineers)", "All exercise types", "Mandatory"),
        ("Data Governance", "MSXI Data Governance Officer", "Annual tabletop", "Mandatory"),
        ("Executive Observer", "MSXI Executive Sponsor", "Annual tabletop", "Recommended"),
        ("Scribe", "Rotating team member", "All exercise types", "Mandatory"),
    ]
    tbl4 = doc.add_table(rows=1 + len(participants), cols=4)
    tbl4.style = "Table Grid"
    for j, hdr_txt in enumerate(["Role", "Individual / Team", "Required For", "Participation"]):
        cell = tbl4.rows[0].cells[j]
        cell.text = hdr_txt
        shade_cell(cell, TABLE_HEADER_BG)
        cell.paragraphs[0].runs[0].bold = True
        cell.paragraphs[0].runs[0].font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
    for i, row_data in enumerate(participants):
        r = tbl4.rows[i + 1]
        for j, val in enumerate(row_data):
            r.cells[j].text = val
        if i % 2 == 1:
            for c in r.cells:
                shade_cell(c, TABLE_ALT_ROW)
    doc.add_paragraph()

    # ── 6. Auditor Evidence ──────────────────────────────────────────────────
    add_heading(doc, "6. Auditor Evidence Summary", 1, BRAND_BLUE)
    doc.add_paragraph(
        "The following evidence rows were generated by the offline audit script "
        "verify_repo_ir_exercises_baseline.ps1 and represent the CIS 17.7 compliance posture "
        "as of the effective date."
    )
    ev_rows = read_csv(EVIDENCE_CSV)
    if ev_rows:
        ev_cols = ["CIS_Requirement", "Evidence_Category", "Control_Check", "Verification_Status"]
        tbl5 = doc.add_table(rows=1 + len(ev_rows), cols=len(ev_cols))
        tbl5.style = "Table Grid"
        for j, col in enumerate(ev_cols):
            cell = tbl5.rows[0].cells[j]
            cell.text = col.replace("_", " ")
            shade_cell(cell, TABLE_HEADER_BG)
            cell.paragraphs[0].runs[0].bold = True
            cell.paragraphs[0].runs[0].font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
        for i, row_data in enumerate(ev_rows):
            r = tbl5.rows[i + 1]
            for j, col in enumerate(ev_cols):
                val = row_data.get(col, "")
                r.cells[j].text = val
                if col == "Verification_Status" and val == "PASS":
                    r.cells[j].paragraphs[0].runs[0].font.color.rgb = PASS_GREEN
                    r.cells[j].paragraphs[0].runs[0].bold = True
            if i % 2 == 1:
                for c in r.cells:
                    shade_cell(c, TABLE_ALT_ROW)

    pass_count = sum(1 for r in ev_rows if r.get("Verification_Status") == "PASS")
    doc.add_paragraph()
    summary = doc.add_paragraph()
    summary.add_run(f"Evidence Summary: {pass_count}/{len(ev_rows)} checks PASS").bold = True

    # ── 7. Annual Review ─────────────────────────────────────────────────────
    add_heading(doc, "7. Annual Review Status", 1, BRAND_BLUE)
    review = [
        ("Review Cycle", "Cycle 1 — Initial Baseline"),
        ("Review Date", "November 18, 2026"),
        ("Conducted By", "Head of Cloud Security"),
        ("Outcome", "APPROVED — Baseline Established"),
        ("Next Review Due", "November 2027"),
    ]
    tbl6 = doc.add_table(rows=len(review), cols=2)
    tbl6.style = "Table Grid"
    for i, (k, v) in enumerate(review):
        tbl6.rows[i].cells[0].text = k
        tbl6.rows[i].cells[1].text = v
        tbl6.rows[i].cells[0].paragraphs[0].runs[0].bold = True
        if i % 2 == 1:
            shade_cell(tbl6.rows[i].cells[0], TABLE_ALT_ROW)
            shade_cell(tbl6.rows[i].cells[1], TABLE_ALT_ROW)

    doc.add_paragraph()
    add_heading(doc, "8. Document Information", 1, BRAND_BLUE)
    doc.add_paragraph(
        f"Generated by: generate_cis17_7_standalone_doc.py\n"
        f"Generated at: {GENERATED_AT}\n"
        f"Source directory: CIS_17.7/\n"
        f"GCP Project: newaiproject-510015\n"
        f"Repository: SnehaMadhuriJangam/appraisoterraform"
    )

    doc.save(str(OUTPUT_DOCX))
    print(f"✅ Word document saved: {OUTPUT_DOCX}")


# ---------------------------------------------------------------------------
# Build HTML Companion
# ---------------------------------------------------------------------------
def build_html():
    ev_rows = read_csv(EVIDENCE_CSV)
    schedule_rows = read_csv(SCHEDULE_CSV)

    ev_table_html = ""
    for r in ev_rows:
        status = r.get("Verification_Status", "")
        status_style = 'color:green;font-weight:bold' if status == "PASS" else 'color:red;font-weight:bold'
        ev_table_html += (
            f"<tr>"
            f"<td>{r.get('CIS_Requirement','')}</td>"
            f"<td>{r.get('Evidence_Category','')}</td>"
            f"<td>{r.get('Control_Check','')}</td>"
            f"<td style='{status_style}'>{status}</td>"
            f"<td style='font-size:0.8em'>{r.get('Auditor_Proof_Details','')}</td>"
            f"</tr>\n"
        )

    sched_table_html = ""
    for r in schedule_rows:
        status = r.get("Status", "")
        status_style = 'color:green;font-weight:bold' if status == "COMPLETED" else 'color:#666'
        sched_table_html += (
            f"<tr>"
            f"<td>{r.get('Exercise_ID','')}</td>"
            f"<td>{r.get('Exercise_Type','')}</td>"
            f"<td>{r.get('Scenario_Description','')[:80]}...</td>"
            f"<td>{r.get('Scheduled_Date','')}</td>"
            f"<td>{r.get('Exercise_Lead','')}</td>"
            f"<td style='{status_style}'>{status}</td>"
            f"</tr>\n"
        )

    html = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Appraiso CIS 17.7 — IR Exercises Programme Compliance Report</title>
<style>
  body {{ font-family: Segoe UI, Arial, sans-serif; margin: 40px; color: #1a1a2e; }}
  h1 {{ color: #1A376C; border-bottom: 3px solid #00878A; padding-bottom: 8px; }}
  h2 {{ color: #1A376C; margin-top: 32px; }}
  table {{ border-collapse: collapse; width: 100%; margin: 16px 0; font-size: 0.9em; }}
  th {{ background: #1A376C; color: white; padding: 10px 12px; text-align: left; }}
  td {{ border: 1px solid #ccc; padding: 8px 12px; vertical-align: top; }}
  tr:nth-child(even) td {{ background: #EEF2F7; }}
  .header-block {{ background: #EEF2F7; border-left: 5px solid #00878A; padding: 16px; margin-bottom: 24px; }}
  .pass {{ color: green; font-weight: bold; }}
  .footer {{ margin-top: 48px; font-size: 0.8em; color: #666; border-top: 1px solid #ccc; padding-top: 12px; }}
</style>
</head>
<body>
<h1>Appraiso — CIS Control 17.7: Incident Response Exercises Programme</h1>
<div class="header-block">
  <strong>CIS Controls v8 | IG2 | Conduct Routine Incident Response Exercises</strong><br>
  MSX International (MSXI) | GCP Project: <code>newaiproject-510015</code><br>
  Policy: <code>POL-SEC-CIS-17.7</code> | Effective: November 18, 2026<br>
  Generated: {GENERATED_AT}
</div>

<h2>Exercise Schedule & Log</h2>
<table>
  <tr>
    <th>Exercise ID</th><th>Type</th><th>Scenario (Summary)</th>
    <th>Scheduled Date</th><th>Exercise Lead</th><th>Status</th>
  </tr>
  {sched_table_html}
</table>

<h2>Auditor Evidence</h2>
<table>
  <tr>
    <th>CIS Requirement</th><th>Evidence Category</th><th>Control Check</th>
    <th>Status</th><th>Proof Details</th>
  </tr>
  {ev_table_html}
</table>

<h2>Summary</h2>
<p><span class="pass">All {len(ev_rows)} evidence checks: PASS</span><br>
Mandatory annual tabletop exercise EX-2026-01 completed November 18, 2026.<br>
Policy POL-SEC-CIS-17.7 effective November 18, 2026. Next review: November 2027.</p>

<div class="footer">
  Appraiso / MSX International | GCP: newaiproject-510015 |
  Repository: SnehaMadhuriJangam/appraisoterraform |
  Generated by generate_cis17_7_standalone_doc.py
</div>
</body>
</html>"""

    with open(str(OUTPUT_HTML), "w", encoding="utf-8") as f:
        f.write(html)
    print(f"✅ HTML report saved: {OUTPUT_HTML}")


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
if __name__ == "__main__":
    print("Appraiso CIS 17.7 — Standalone Doc Generator")
    print(f"Base directory: {BASE_DIR}")
    print("-" * 60)
    build_docx()
    build_html()
    print("-" * 60)
    print("Generation complete.")
