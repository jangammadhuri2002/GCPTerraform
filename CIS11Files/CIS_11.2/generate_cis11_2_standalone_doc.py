"""
Generates the Appraiso-specific Word document (.docx) and printable HTML/PDF report
for CIS Safeguard 11.2 (Perform Automated Backups).
Reads AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv dynamically so the matrix
remains the single source of truth.
"""

import csv
import html
import os
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
CSV_PATH = os.path.join(BASE_DIR, "AUTOMATED_BACKUP_SCHEDULE_MATRIX.csv")
DOCX_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.2_Perform_Automated_Backups.docx")
HTML_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.2_Perform_Automated_Backups.html")


def load_matrix():
    with open(CSV_PATH, mode="r", encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def set_cell_background(cell, hex_color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
    tcPr.append(shd)


def set_cell_margins(cell, top=80, bottom=80, left=110, right=110):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement("w:tcMar")
    for side, val in [("top", top), ("bottom", bottom), ("left", left), ("right", right)]:
        node = OxmlElement(f"w:{side}")
        node.set(qn("w:w"), str(val))
        node.set(qn("w:type"), "dxa")
        tcMar.append(node)
    tcPr.append(tcMar)


def add_heading(doc, text, level=1, color=RGBColor(15, 42, 74)):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(14 if level == 1 else 10)
    p.paragraph_format.space_after = Pt(4)
    run = p.add_run(text)
    run.font.bold = True
    run.font.size = Pt(14 if level == 1 else 11.5)
    run.font.color.rgb = color
    return p


def add_styled_table(doc, headers, rows, col_widths=None):
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.style = "Table Grid"
    table.autofit = False

    hdr_cells = table.rows[0].cells
    for idx, text in enumerate(headers):
        hdr_cells[idx].text = ""
        p = hdr_cells[idx].paragraphs[0]
        r = p.add_run(text)
        r.font.bold = True
        r.font.size = Pt(8.5)
        r.font.color.rgb = RGBColor(255, 255, 255)
        set_cell_background(hdr_cells[idx], "0F2A4A")
        set_cell_margins(hdr_cells[idx])
        if col_widths:
            hdr_cells[idx].width = Inches(col_widths[idx])

    for r_idx, row_vals in enumerate(rows):
        row_cells = table.rows[r_idx + 1].cells
        bg = "F5F8FC" if r_idx % 2 == 1 else "FFFFFF"
        for c_idx, val in enumerate(row_vals):
            row_cells[c_idx].text = ""
            p = row_cells[c_idx].paragraphs[0]
            r = p.add_run(str(val))
            r.font.size = Pt(8)
            set_cell_background(row_cells[c_idx], bg)
            set_cell_margins(row_cells[c_idx])
            if col_widths:
                row_cells[c_idx].width = Inches(col_widths[c_idx])
    return table


def create_docx(matrix_rows):
    doc = Document()
    for section in doc.sections:
        section.top_margin = Inches(0.7)
        section.bottom_margin = Inches(0.7)
        section.left_margin = Inches(0.65)
        section.right_margin = Inches(0.65)

    navy = RGBColor(15, 42, 74)
    slate = RGBColor(70, 80, 95)

    p_hdr = doc.add_paragraph()
    p_hdr.paragraph_format.space_after = Pt(2)
    r_hdr = p_hdr.add_run("APPRAISO AI VEHICLE AUDIT PLATFORM - SECURITY GOVERNANCE")
    r_hdr.font.size = Pt(10)
    r_hdr.font.bold = True
    r_hdr.font.color.rgb = slate

    p_title = doc.add_paragraph()
    p_title.paragraph_format.space_after = Pt(4)
    r_title = p_title.add_run("CIS 11.2: Perform Automated Backups (SOP)")
    r_title.font.size = Pt(20)
    r_title.font.bold = True
    r_title.font.color.rgb = navy

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(12)
    r_sub = p_sub.add_run(
        "Predefined Schedules, Frequency Standards, Failure Alerting & Method A Terraform Baseline\n"
        "CIS Critical Security Controls v8 / v8.1 - Safeguard 11.2 (Implementation Group 1)"
    )
    r_sub.font.size = Pt(10.5)
    r_sub.font.italic = True
    r_sub.font.color.rgb = slate

    add_styled_table(
        doc,
        ["Document Attribute", "Specification"],
        [
            ("Document Identifier", "POL-SEC-CIS-11.2 (Version 1.0.0)"),
            ("Target Scope", "All Workload GCP Projects (DEV newaiproject-510015, NPD smart-audit-engine-npd, QA, PROD)"),
            ("Effective & Next Review", "Effective: November 13, 2026 | Next Mandatory Annual Review: November 13, 2027"),
            ("Implementation Method", "Method A: Day-1 Infrastructure as Code (Terraform-First Provisioning)"),
            ("Approval Status", "APPROVED & ACTIVE (Cycle 1 Baseline Ratified)"),
        ],
        col_widths=[2.1, 5.0],
    )

    add_heading(doc, "1. Executive Summary & CIS 11.2 Mandate")
    doc.add_paragraph(
        "CIS Safeguard 11.2 mandates that in-scope enterprise assets are backed up on a predefined schedule "
        "(at a minimum weekly, and daily for sensitive data) completely automatically without reliance on manual "
        "human operations. Appraiso satisfies this by enforcing automated daily Cloud SQL backups at 02:00 UTC "
        "with 7-day PITR, continuous GCS object versioning, daily 02:00 UTC Qdrant VM disk snapshots, and "
        "automated failure alerts via Cloud Monitoring."
    )

    add_heading(doc, "2. Predefined Schedule & Frequency Standards")
    add_styled_table(
        doc,
        ["Data Asset", "Classification", "Schedule", "Start Time", "Retention Window", "Automation Mechanism"],
        [
            ("Cloud SQL Database", "Restricted / Confidential", "Daily Automated", "02:00 UTC", "30 Backups + 7d PITR", "Cloud SQL Automated Backup Engine"),
            ("Evidence & Audit Buckets", "Confidential", "Continuous", "Real-Time", "365d + 30d versions + 7d soft-delete", "GCS Object Versioning + Soft Delete"),
            ("Signed Audit PDF Reports", "Confidential", "Continuous", "Real-Time", "6 Years + 90d versions + 7d soft-delete", "GCS Object Versioning + Retention Policy"),
            ("Qdrant Vector VM Disk", "Confidential", "Daily Automated", "02:00 UTC", "30 Days Snapshots", "GCE Disk Resource Policy Snapshot Schedule"),
            ("Qdrant Backup Bucket", "Confidential", "Daily Automated", "03:00 UTC", "90 Days Retention", "Qdrant Snapshot API + GCS Sync"),
            ("Secret Manager Secrets", "Restricted", "Continuous", "Real-Time", "Permanent Active + Prior Versions", "Secret Manager Automated Versioning"),
            ("Terraform Remote State", "Internal", "Continuous", "Real-Time", "30d versions + 7d soft-delete", "GCS Object Versioning Engine"),
        ],
        col_widths=[1.5, 1.3, 1.0, 0.8, 1.3, 1.5],
    )

    add_heading(doc, "3. Complete Asset Automated Backup Schedule Matrix")
    matrix_table_rows = [
        (
            r["Asset_ID"],
            r["Appraiso_Asset_Name"],
            r["Backup_Schedule"],
            r["Start_Time_UTC"],
            r["Backup_Retention_Window"],
            r["Failure_Alerting_Mechanism"],
        )
        for r in matrix_rows
    ]
    add_styled_table(
        doc,
        ["ID", "Asset Name", "Schedule", "Start Time", "Retention", "Failure Alerting"],
        matrix_table_rows,
        col_widths=[0.8, 1.8, 1.1, 0.8, 1.2, 1.7],
    )

    add_heading(doc, "4. Backup Failure Alerting & Monitoring")
    for bullet in [
        "Cloud SQL Backup Failure: Monitored via Cloud Audit Log metric filter on cloudsql.instances.backupRun severity>=ERROR.",
        "GCE Snapshot Schedule Failure: Monitored via compute.googleapis.com/disk/snapshot_schedule_policy_status.",
        "Notification SLA: Automated alerts dispatch to Platform Engineering on-call notification channels within 15 minutes.",
        "Pre-Restore Validation: Verification that backups are complete and uncorrupted prior to deployment cutover.",
    ]:
        p = doc.add_paragraph(style="List Bullet")
        p.add_run(bullet).font.size = Pt(9.5)

    add_heading(doc, "5. Annual Review & Sign-Off Record")
    add_styled_table(
        doc,
        ["Cycle", "Review Date", "Reviewer", "Approver", "Status"],
        [
            ("Cycle 1 (Initial)", "November 13, 2026", "Cloud Security Engineering Lead", "Head of Information Security & Compliance", "APPROVED & ACTIVE"),
            ("Cycle 2 (Next)", "Scheduled Nov 2027", "Cloud Security Lead", "CISO / Head of InfoSec", "Upcoming"),
        ],
        col_widths=[1.2, 1.3, 1.6, 1.7, 1.3],
    )

    doc.save(DOCX_PATH)
    print(f"[+] Generated Word document: {DOCX_PATH}")


def create_html(matrix_rows):
    rows_html = "\n".join(
        "<tr>"
        f"<td><strong>{html.escape(r['Asset_ID'])}</strong></td>"
        f"<td>{html.escape(r['Appraiso_Asset_Name'])}</td>"
        f"<td>{html.escape(r['Component_Type'])}</td>"
        f"<td>{html.escape(r['Backup_Schedule'])}</td>"
        f"<td>{html.escape(r['Start_Time_UTC'])}</td>"
        f"<td>{html.escape(r['Backup_Retention_Window'])}</td>"
        f"<td>{html.escape(r['Automation_Engine'])}</td>"
        f"<td>{html.escape(r['Failure_Alerting_Mechanism'])}</td>"
        "</tr>"
        for r in matrix_rows
    )

    html_doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Appraiso CIS 11.2 - Perform Automated Backups (SOP)</title>
<style>
  body {{ font-family: 'Segoe UI', Arial, sans-serif; color: #1f2937; margin: 0; padding: 32px; background: #f8fafc; }}
  .container {{ max-width: 1150px; margin: 0 auto; background: #ffffff; padding: 36px 42px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.06); }}
  .eyebrow {{ font-size: 12px; font-weight: 700; letter-spacing: 0.08em; color: #475569; text-transform: uppercase; }}
  h1 {{ color: #0f2a4a; margin: 6px 0 4px 0; font-size: 26px; }}
  .subtitle {{ color: #475569; font-style: italic; margin-bottom: 22px; }}
  h2 {{ color: #0f2a4a; border-bottom: 2px solid #e2e8f0; padding-bottom: 6px; margin-top: 28px; font-size: 18px; }}
  table {{ width: 100%; border-collapse: collapse; margin: 14px 0 22px 0; font-size: 13px; }}
  th {{ background: #0f2a4a; color: #ffffff; text-align: left; padding: 9px 10px; }}
  td {{ border: 1px solid #cbd5e1; padding: 8px 10px; vertical-align: top; }}
  tr:nth-child(even) td {{ background: #f8fafc; }}
  .badge-pass {{ display: inline-block; background: #dcfce7; color: #166534; font-weight: 700; padding: 3px 10px; border-radius: 999px; font-size: 12px; }}
  ul {{ line-height: 1.65; }}
  @media print {{ body {{ background: #fff; padding: 0; }} .container {{ box-shadow: none; padding: 0; }} }}
</style>
</head>
<body>
<div class="container">
  <div class="eyebrow">Appraiso AI Vehicle Audit Platform — Security Governance</div>
  <h1>CIS 11.2: Perform Automated Backups (SOP)</h1>
  <div class="subtitle">CIS Critical Security Controls v8 / v8.1 — Safeguard 11.2 (Implementation Group 1)</div>

  <table>
    <tr><th style="width:28%;">Document Attribute</th><th>Value</th></tr>
    <tr><td><strong>Document ID &amp; Version</strong></td><td><code>POL-SEC-CIS-11.2</code> (v1.0.0)</td></tr>
    <tr><td><strong>Target GCP Scope</strong></td><td>DEV (<code>newaiproject-510015</code>), NPD (<code>smart-audit-engine-npd</code>), QA (<code>smart-audit-engine-qa</code>), PROD (<code>smart-audit-engine-prd</code>)</td></tr>
    <tr><td><strong>Predefined Schedules</strong></td><td>Daily at 02:00 UTC (Cloud SQL &amp; Qdrant VM) | Real-Time Continuous (GCS Buckets &amp; Secrets)</td></tr>
    <tr><td><strong>Implementation Method</strong></td><td>Method A (Day-1 Infrastructure as Code - Terraform First)</td></tr>
    <tr><td><strong>Approval Status</strong></td><td><span class="badge-pass">APPROVED &amp; ACTIVE (CYCLE 1 BASELINE)</span></td></tr>
  </table>

  <h2>1. Predefined Schedule &amp; Frequency Standards</h2>
  <table>
    <tr><th>Asset</th><th>Frequency</th><th>Start Time</th><th>Retention</th><th>Automation Engine</th></tr>
    <tr><td><strong>Cloud SQL Database</strong></td><td>Daily Automated</td><td>02:00 UTC</td><td>30 Backups + 7d PITR</td><td>Cloud SQL Automated Backup Service</td></tr>
    <tr><td><strong>Evidence Media Buckets</strong></td><td>Continuous</td><td>Real-Time</td><td>365d + 30d versions + 7d soft-delete</td><td>GCS Object Versioning + Soft Delete</td></tr>
    <tr><td><strong>Signed Audit Reports</strong></td><td>Continuous</td><td>Real-Time</td><td>6 Years + 90d versions + 7d soft-delete</td><td>GCS Object Versioning + Retention Policy</td></tr>
    <tr><td><strong>Qdrant Vector VM Disk</strong></td><td>Daily Automated</td><td>02:00 UTC</td><td>30 Days Snapshots</td><td>GCE Disk Snapshot Schedule Policy</td></tr>
    <tr><td><strong>Secret Manager Secrets</strong></td><td>Continuous</td><td>Real-Time</td><td>Permanent Active + Prior Versions</td><td>Secret Manager Automated Versioning</td></tr>
    <tr><td><strong>Terraform Remote State</strong></td><td>Continuous</td><td>Real-Time</td><td>30d noncurrent versions + 7d soft-delete</td><td>GCS Object Versioning Engine</td></tr>
  </table>

  <h2>2. Complete Asset Automated Backup Schedule Matrix</h2>
  <table>
    <tr><th>ID</th><th>Asset Name</th><th>Type</th><th>Schedule</th><th>Time</th><th>Retention</th><th>Engine</th><th>Alerting</th></tr>
    {rows_html}
  </table>

  <h2>3. Automated Backup Failure Alerting</h2>
  <ul>
    <li><strong>Cloud SQL Backup Failures:</strong> Log-based alert on <code>protoPayload.methodName="cloudsql.instances.backupRun"</code> severity &gt;= ERROR.</li>
    <li><strong>GCE Snapshot Failures:</strong> Metric alert on <code>compute.googleapis.com/disk/snapshot_schedule_policy_status</code>.</li>
    <li><strong>Alert SLA:</strong> Automated notification dispatched to DevOps/Platform team within 15 minutes.</li>
  </ul>

  <h2>4. Annual Executive Approval Record</h2>
  <table>
    <tr><th>Cycle</th><th>Review Date</th><th>Reviewed By</th><th>Approved By</th><th>Status</th></tr>
    <tr><td>Cycle 1 (Initial)</td><td>November 13, 2026</td><td>Cloud Security Engineering Lead</td><td>Head of Information Security &amp; Compliance</td><td><span class="badge-pass">COMPLIANT &amp; RATIFIED</span></td></tr>
  </table>
</div>
</body>
</html>
"""
    with open(HTML_PATH, "w", encoding="utf-8") as f:
        f.write(html_doc)
    print(f"[+] Generated Printable HTML report: {HTML_PATH}")


if __name__ == "__main__":
    rows = load_matrix()
    create_docx(rows)
    create_html(rows)
