"""
Generates the Appraiso-specific Word document (.docx) and printable HTML/PDF report
for CIS Safeguard 11.1 (Establish and Maintain a Data Recovery Process).
Reads DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv dynamically so the matrix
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
CSV_PATH = os.path.join(BASE_DIR, "DATA_RECOVERY_SCOPE_AND_PRIORITY_MATRIX.csv")
DOCX_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.1_Data_Recovery_Process.docx")
HTML_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.1_Data_Recovery_Process.html")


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
    r_title = p_title.add_run("CIS 11.1: Enterprise Data Recovery Process (SOP)")
    r_title.font.size = Pt(20)
    r_title.font.bold = True
    r_title.font.color.rgb = navy

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(12)
    r_sub = p_sub.add_run(
        "Formal Scope, Tiered RTO/RPO Prioritization, Backup Security Controls & Annual Review Record\n"
        "CIS Critical Security Controls v8 / v8.1 - Safeguard 11.1 (Implementation Group 1)"
    )
    r_sub.font.size = Pt(10.5)
    r_sub.font.italic = True
    r_sub.font.color.rgb = slate

    add_styled_table(
        doc,
        ["Document Attribute", "Specification"],
        [
            ("Document Identifier", "POL-SEC-CIS-11.1 (Version 1.0.0)"),
            ("Target GCP Scope", "DEV (newaiproject-510015), NPD (smart-audit-engine-npd), QA (smart-audit-engine-qa), PROD (smart-audit-engine-prd)"),
            ("Effective & Next Review", "Effective: November 12, 2026 | Next Annual Review: November 12, 2027"),
            ("Policy Owner & Approver", "Owner: Head of Cloud Security & Platform Engineering | Approver: Head of InfoSec & Compliance"),
            ("Compliance Status", "APPROVED & ACTIVE (Cycle 1 Baseline Ratified)"),
        ],
        col_widths=[2.1, 5.0],
    )

    add_heading(doc, "1. Purpose & CIS 11.1 Mandate")
    doc.add_paragraph(
        "This Standard Operating Procedure establishes Appraiso's formal Data Recovery Process to restore "
        "in-scope cloud databases, vehicle inspection media, AI vector indexes, secrets, and Terraform "
        "infrastructure state to a pre-incident, trusted state. It fulfills all four CIS 11.1 requirements: "
        "(1) Scope definition, (2) Tiered recovery prioritization (RTO/RPO & sequence), (3) Security of backup "
        "data, and (4) Annual & change-triggered review governance."
    )

    add_heading(doc, "2. Recovery Prioritization & Tiered RTO/RPO Targets")
    add_styled_table(
        doc,
        ["Tier & Order", "Asset Group", "Target RTO", "Target RPO", "Primary Recovery Mechanism"],
        [
            ("Tier 0 (1st)", "Secret Manager (DC-08), TF State (DC-11), GitHub IaC (IAC-01)", "<= 1 Hour", "0 (Versioned)", "GCS versioned tfstate + Secret Manager versions + Terraform apply"),
            ("Tier 1 (2nd)", "Cloud SQL MS SQL (DC-02, 03, 04, 06, 07, 18, 22)", "<= 4 Hours", "<= 15 Min", "Cloud SQL 7-day PITR clone or 30-day automated daily backup"),
            ("Tier 1 (3rd)", "Cloud Run Backend API (APP-01)", "<= 2 Hours (post-DB)", "0 (Stateless)", "Redeploy verified Artifact Registry digest via GitHub WIF"),
            ("Tier 2 (4th)", "Evidence & Signed Audit Buckets (DC-01, DC-09)", "<= 8 Hours", "<= 24 Hours", "GCS Object Versioning + 7-day Soft Delete + isolated backup copy"),
            ("Tier 2 (5th)", "Qdrant Vector DB (DC-05) & SQL Export Buckets", "<= 8 Hours", "<= 24 Hours", "GCE disk snapshot + Qdrant collection snapshot restore"),
            ("Tier 3 (6th)", "OEM Reference Docs, Static Logos (DC-21), Quarantine (DC-12)", "<= 24 Hours", "<= 24-72 Hours", "GCS versioning/soft-delete or re-sync from authoritative source"),
        ],
        col_widths=[1.0, 2.2, 1.0, 1.0, 1.9],
    )

    add_heading(doc, "3. In-Scope & Out-of-Scope Asset Inventory")
    matrix_table_rows = [
        (
            r["Asset_ID"],
            r["Appraiso_Asset_Name"],
            r["Recovery_Tier"],
            r["RTO_Target"],
            r["RPO_Target"],
            r["Primary_Backup_Mechanism"],
        )
        for r in matrix_rows
    ]
    add_styled_table(
        doc,
        ["ID", "Appraiso Asset", "Tier", "RTO", "RPO", "Backup / Recovery Mechanism"],
        matrix_table_rows,
        col_widths=[0.75, 1.65, 1.15, 0.85, 0.9, 1.8],
    )

    add_heading(doc, "4. Security Controls Protecting Backup & Recovery Data")
    for bullet in [
        "Encryption at Rest & in Transit: AES-256 across Cloud SQL backups/PITR, GCS object versions, GCE snapshots, and Secret Manager (TLS 1.2+ / SSL ENCRYPTED_ONLY).",
        "No Public Exposure: uniform_bucket_level_access = true and public_access_prevention = 'enforced' on all backup and recovery GCS buckets.",
        "Separation of Duties: Runtime SA (appraiso-backend-${ENV}) holds only objectViewer/objectCreator and secretAccessor; zero backup/snapshot delete rights.",
        "Ransomware & Deletion Protection: Cloud SQL deletion_protection = true; GCS versioning + 7-day soft_delete_policy (604800s).",
        "Clean-State Verification: Restore into isolated clone first, verify timestamp predates compromise, and run DBCC CHECKDB before cutover.",
    ]:
        p = doc.add_paragraph(style="List Bullet")
        p.add_run(bullet).font.size = Pt(9.5)

    add_heading(doc, "5. Annual Review & Ratification Sign-Off")
    add_styled_table(
        doc,
        ["Cycle", "Date", "Reviewer", "Approver", "Status"],
        [
            ("Cycle 1 (Initial)", "November 12, 2026", "Cloud Security Engineering Lead", "Head of Information Security & Compliance", "APPROVED & ACTIVE"),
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
        f"<td>{html.escape(r['Recovery_Tier'])}</td>"
        f"<td>{html.escape(r['Restore_Priority_Order'])}</td>"
        f"<td>{html.escape(r['RTO_Target'])}</td>"
        f"<td>{html.escape(r['RPO_Target'])}</td>"
        f"<td>{html.escape(r['Primary_Backup_Mechanism'])}</td>"
        f"<td>{html.escape(r['Backup_Security_Controls'])}</td>"
        "</tr>"
        for r in matrix_rows
    )

    html_doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Appraiso CIS 11.1 - Data Recovery Process (SOP)</title>
<style>
  body {{ font-family: 'Segoe UI', Arial, sans-serif; color: #1f2937; margin: 0; padding: 32px; background: #f8fafc; }}
  .container {{ max-width: 1100px; margin: 0 auto; background: #ffffff; padding: 36px 42px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.06); }}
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
  <h1>CIS 11.1: Enterprise Data Recovery Process (SOP)</h1>
  <div class="subtitle">CIS Critical Security Controls v8 / v8.1 — Safeguard 11.1 (Implementation Group 1)</div>

  <table>
    <tr><th style="width:28%;">Document Attribute</th><th>Value</th></tr>
    <tr><td><strong>Document ID &amp; Version</strong></td><td><code>POL-SEC-CIS-11.1</code> (v1.0.0)</td></tr>
    <tr><td><strong>Target GCP Scope</strong></td><td>DEV (<code>newaiproject-510015</code>), NPD (<code>smart-audit-engine-npd</code>), QA (<code>smart-audit-engine-qa</code>), PROD (<code>smart-audit-engine-prd</code>)</td></tr>
    <tr><td><strong>Effective / Next Review</strong></td><td>November 12, 2026 &rarr; Next Annual Review: November 12, 2027</td></tr>
    <tr><td><strong>Approval Status</strong></td><td><span class="badge-pass">APPROVED &amp; ACTIVE (CYCLE 1 BASELINE)</span></td></tr>
  </table>

  <h2>1. Tiered Recovery Prioritization (Restore Sequence, RTO &amp; RPO)</h2>
  <table>
    <tr><th>Tier</th><th>Order</th><th>Appraiso Systems</th><th>Target RTO</th><th>Target RPO</th><th>Primary Recovery Mechanism</th></tr>
    <tr><td><strong>Tier 0</strong></td><td>1st</td><td>Secret Manager (DC-08), TF State (DC-11), GitHub IaC</td><td>&lt;= 1 Hour</td><td>0 (Versioned)</td><td>GCS versioned tfstate + Secret Manager versions + Terraform apply</td></tr>
    <tr><td><strong>Tier 1</strong></td><td>2nd</td><td>Cloud SQL MS SQL (DC-02, 03, 04, 06, 07, 18, 22)</td><td>&lt;= 4 Hours</td><td>&lt;= 15 Minutes</td><td>Cloud SQL 7-day PITR clone or 30-day daily backup restore</td></tr>
    <tr><td><strong>Tier 1</strong></td><td>3rd</td><td>Cloud Run Backend API (APP-01)</td><td>&lt;= 2 Hours (post-DB)</td><td>0 (Stateless)</td><td>Redeploy verified Artifact Registry digest via GitHub WIF</td></tr>
    <tr><td><strong>Tier 2</strong></td><td>4th</td><td>Evidence Media (DC-01) &amp; Signed Audit Reports (DC-09)</td><td>&lt;= 8 Hours</td><td>&lt;= 24 Hours</td><td>GCS Object Versioning + 7-day Soft Delete + isolated copy</td></tr>
    <tr><td><strong>Tier 2</strong></td><td>5th</td><td>Qdrant Vector DB (DC-05) &amp; SQL Export Buckets</td><td>&lt;= 8 Hours</td><td>&lt;= 24 Hours</td><td>GCE disk snapshot + Qdrant collection snapshot restore</td></tr>
    <tr><td><strong>Tier 3</strong></td><td>6th</td><td>OEM Reference Docs, Static Logos (DC-21), Quarantine (DC-12)</td><td>&lt;= 24 Hours</td><td>&lt;= 24-72 Hours</td><td>GCS versioning / soft-delete or authoritative source re-sync</td></tr>
  </table>

  <h2>2. In-Scope &amp; Out-of-Scope Asset Recovery Matrix</h2>
  <table>
    <tr><th>ID</th><th>Asset</th><th>Tier</th><th>Order</th><th>RTO</th><th>RPO</th><th>Backup Mechanism</th><th>Security Controls</th></tr>
    {rows_html}
  </table>

  <h2>3. Security Controls on Backup &amp; Recovery Data</h2>
  <ul>
    <li><strong>Encryption:</strong> AES-256 at rest (GMEK / Cloud HSM) and TLS 1.2+ / Cloud SQL <code>ENCRYPTED_ONLY</code> in transit.</li>
    <li><strong>Public Access Prevention:</strong> <code>uniform_bucket_level_access = true</code> and <code>public_access_prevention = "enforced"</code> on all recovery buckets.</li>
    <li><strong>Separation of Duties:</strong> Runtime SA lacks <code>storage.admin</code>, <code>cloudsql.admin</code>, and snapshot delete permissions.</li>
    <li><strong>Deletion &amp; Ransomware Safeguards:</strong> Cloud SQL <code>deletion_protection = true</code>; GCS object versioning and 7-day <code>soft_delete_policy</code>.</li>
    <li><strong>Clean-State Check:</strong> Always restore to an isolated clone predating compromise and validate integrity before cutover.</li>
  </ul>

  <h2>4. Executive Approval Record (Cycle 1)</h2>
  <table>
    <tr><th>Cycle</th><th>Review Date</th><th>Reviewed By</th><th>Approved By</th><th>Status</th></tr>
    <tr><td>Cycle 1 (Initial)</td><td>November 12, 2026</td><td>Cloud Security Engineering Lead</td><td>Head of Information Security &amp; Compliance</td><td><span class="badge-pass">COMPLIANT &amp; RATIFIED</span></td></tr>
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
