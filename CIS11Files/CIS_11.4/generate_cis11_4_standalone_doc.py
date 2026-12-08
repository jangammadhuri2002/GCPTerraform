"""
Generates the Appraiso-specific Word document (.docx) and printable HTML/PDF report
for CIS Safeguard 11.4 (Establish and Maintain an Isolated Instance of Recovery Data).
Reads ISOLATED_RECOVERY_INSTANCE_MATRIX.csv dynamically so the matrix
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
CSV_PATH = os.path.join(BASE_DIR, "ISOLATED_RECOVERY_INSTANCE_MATRIX.csv")
DOCX_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.4_Isolated_Recovery_Instance.docx")
HTML_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.4_Isolated_Recovery_Instance.html")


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
    r_title = p_title.add_run("CIS 11.4: Isolated Instance of Recovery Data (SOP)")
    r_title.font.size = Pt(20)
    r_title.font.bold = True
    r_title.font.color.rgb = navy

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(12)
    r_sub = p_sub.add_run(
        "Dual-Layer Isolation Architecture, GCS Object Retention Lock (WORM), Zero Runtime Access & DR Runbook\n"
        "CIS Critical Security Controls v8 / v8.1 - Safeguard 11.4 (Implementation Group 1)"
    )
    r_sub.font.size = Pt(10.5)
    r_sub.font.italic = True
    r_sub.font.color.rgb = slate

    add_styled_table(
        doc,
        ["Document Attribute", "Specification"],
        [
            ("Document Identifier", "POL-SEC-CIS-11.4 (Version 1.0.0)"),
            ("Target Scope", "All Workload GCP Projects (DEV newaiproject-510015, NPD, QA, PROD)"),
            ("Effective & Next Review", "Effective: November 13, 2026 | Next Mandatory Annual Review: November 13, 2027"),
            ("Isolation Architecture", "Dual-Layer: Dedicated GCS Recovery Vault + Object Retention Lock (WORM) + Zero Runtime IAM"),
            ("Special Architecture Note", "Qdrant Vector DB on GCE VM is formally PAUSED/EXCLUDED due to planned managed vector migration."),
            ("Approval Status", "APPROVED & ACTIVE (Cycle 1 Baseline Ratified)"),
        ],
        col_widths=[2.1, 5.0],
    )

    add_heading(doc, "1. Executive Summary & CIS 11.4 Mandate")
    doc.add_paragraph(
        "CIS Safeguard 11.4 requires the establishment and maintenance of an isolated instance of recovery data, "
        "protecting the organization against catastrophic incidents such as ransomware or root-level project compromise. "
        "Appraiso enforces this via a dedicated Google Cloud Storage Recovery Vault configured with Object Retention Lock "
        "(WORM - Write Once, Read Many) where objects cannot be deleted by ANY project admin, combined with an isolated access "
        "profile where production application runtime service accounts have ZERO access to the vault."
    )

    add_heading(doc, "2. Dual-Layer Isolation Architecture Standards")
    add_styled_table(
        doc,
        ["Isolation Layer", "Mechanism", "Security Guarantee"],
        [
            ("Layer 1: Storage Vault", "Dedicated Recovery Vault Bucket (Dual/Multi-Region)", "Physical geographical separation from primary workload compute zones."),
            ("Layer 2: WORM Lock", "GCS Bucket Lock / Object Retention Policy", "Cryptographically and hypervisor-enforced immutability. Undeletable by any administrator."),
            ("Layer 3: Access Profile", "Isolated IAM Role Assignment", "Production runtime SA (appraiso-backend) is granted ZERO IAM roles on the vault."),
            ("Architecture Scope", "Qdrant Vector DB Migration Exclusion", "Qdrant VM snapshots paused; migrating to managed cloud vector service."),
        ],
        col_widths=[1.8, 2.5, 2.8],
    )

    add_heading(doc, "3. Complete Isolated Recovery Instance Matrix")
    matrix_table_rows = [
        (
            r["Asset_ID"],
            r["Appraiso_Asset_Name"],
            r["Isolated_Recovery_Destination"],
            r["Isolation_Method"],
            r["Immutability_WORM_Control"],
            r["Auditor_Compliance_Status"],
        )
        for r in matrix_rows
    ]
    add_styled_table(
        doc,
        ["ID", "Asset Name", "Isolated Destination", "Isolation Method", "Immutability / WORM", "Status"],
        matrix_table_rows,
        col_widths=[0.8, 1.6, 1.8, 1.4, 1.3, 0.7],
    )

    add_heading(doc, "4. Disaster Recovery Cutover & Air-Gap Runbook")
    for bullet in [
        "Ransomware Isolation: Revoke compromised IAM credentials and WIF tokens immediately upon declaration.",
        "Clean Environment Deployment: Rebuild baseline infrastructure from verified Git repository via Terraform.",
        "Vault Extraction: Disaster Recovery Lead extracts uncorrupted database dumps and audit reports from the isolated vault.",
        "Integrity Check: Validate MD5/CRC32C hashes and execute DBCC CHECKDB before routing dealership traffic.",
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
        f"<td>{html.escape(r['Primary_Workload_Location'])}</td>"
        f"<td>{html.escape(r['Isolated_Recovery_Destination'])}</td>"
        f"<td>{html.escape(r['Isolation_Method'])}</td>"
        f"<td>{html.escape(r['Access_Profile_Isolation'])}</td>"
        f"<td>{html.escape(r['Immutability_WORM_Control'])}</td>"
        f"<td><strong>{html.escape(r['Auditor_Compliance_Status'])}</strong></td>"
        "</tr>"
        for r in matrix_rows
    )

    html_doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Appraiso CIS 11.4 - Isolated Instance of Recovery Data (SOP)</title>
<style>
  body {{ font-family: 'Segoe UI', Arial, sans-serif; color: #1f2937; margin: 0; padding: 32px; background: #f8fafc; }}
  .container {{ max-width: 1250px; margin: 0 auto; background: #ffffff; padding: 36px 42px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.06); }}
  .eyebrow {{ font-size: 12px; font-weight: 700; letter-spacing: 0.08em; color: #475569; text-transform: uppercase; }}
  h1 {{ color: #0f2a4a; margin: 6px 0 4px 0; font-size: 26px; }}
  .subtitle {{ color: #475569; font-style: italic; margin-bottom: 22px; }}
  h2 {{ color: #0f2a4a; border-bottom: 2px solid #e2e8f0; padding-bottom: 6px; margin-top: 28px; font-size: 18px; }}
  table {{ width: 100%; border-collapse: collapse; margin: 14px 0 22px 0; font-size: 13px; }}
  th {{ background: #0f2a4a; color: #ffffff; text-align: left; padding: 9px 10px; }}
  td {{ border: 1px solid #cbd5e1; padding: 8px 10px; vertical-align: top; }}
  tr:nth-child(even) td {{ background: #f8fafc; }}
  .badge-pass {{ display: inline-block; background: #dcfce7; color: #166534; font-weight: 700; padding: 3px 10px; border-radius: 999px; font-size: 12px; }}
  .badge-pause {{ display: inline-block; background: #fef3c7; color: #92400e; font-weight: 700; padding: 3px 10px; border-radius: 999px; font-size: 12px; }}
  ul {{ line-height: 1.65; }}
  @media print {{ body {{ background: #fff; padding: 0; }} .container {{ box-shadow: none; padding: 0; }} }}
</style>
</head>
<body>
<div class="container">
  <div class="eyebrow">Appraiso AI Vehicle Audit Platform — Security Governance</div>
  <h1>CIS 11.4: Isolated Instance of Recovery Data (SOP)</h1>
  <div class="subtitle">CIS Critical Security Controls v8 / v8.1 — Safeguard 11.4 (Implementation Group 1)</div>

  <table>
    <tr><th style="width:28%;">Document Attribute</th><th>Value</th></tr>
    <tr><td><strong>Document ID &amp; Version</strong></td><td><code>POL-SEC-CIS-11.4</code> (v1.0.0)</td></tr>
    <tr><td><strong>Target Scope</strong></td><td>All Workload Projects (DEV <code>newaiproject-510015</code>, NPD, QA, PROD)</td></tr>
    <tr><td><strong>Dual-Layer Isolation</strong></td><td>GCS Object Retention Lock (WORM) + Isolated Access Profile (Zero Runtime Access)</td></tr>
    <tr><td><strong>Special Architecture Note</strong></td><td><span class="badge-pause">QDRANT PAUSED / IN MIGRATION</span> (Legacy VM excluded; migrating to managed vector service)</td></tr>
    <tr><td><strong>Approval Status</strong></td><td><span class="badge-pass">APPROVED &amp; ACTIVE (CYCLE 1 BASELINE)</span></td></tr>
  </table>

  <h2>1. Dual-Layer Isolation Architecture Standards</h2>
  <table>
    <tr><th>Isolation Layer</th><th>Mechanism</th><th>Security Guarantee</th></tr>
    <tr><td><strong>Layer 1: Storage Vault</strong></td><td>Dedicated Recovery Vault Bucket (Dual/Multi-Region)</td><td>Geographical and logical separation from live workload compute.</td></tr>
    <tr><td><strong>Layer 2: WORM Lock</strong></td><td>GCS Object Retention Lock (WORM)</td><td>Physical immutability. Undeletable by ANY project administrator.</td></tr>
    <tr><td><strong>Layer 3: Access Profile</strong></td><td>Isolated IAM Role Assignment</td><td>Runtime SA (<code>appraiso-backend</code>) has ZERO permissions on the vault.</td></tr>
  </table>

  <h2>2. Complete Isolated Recovery Instance Matrix</h2>
  <table>
    <tr><th>ID</th><th>Asset Name</th><th>Live Location</th><th>Isolated Destination</th><th>Method</th><th>Access Isolation</th><th>WORM Control</th><th>Status</th></tr>
    {rows_html}
  </table>

  <h2>3. Annual Executive Approval Record</h2>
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
