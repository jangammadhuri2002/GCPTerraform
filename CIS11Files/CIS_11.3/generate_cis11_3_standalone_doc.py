"""
Generates the Appraiso-specific Word document (.docx) and printable HTML/PDF report
for CIS Safeguard 11.3 (Protect Recovery Data).
Reads BACKUP_DATA_PROTECTION_MATRIX.csv dynamically so the matrix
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
CSV_PATH = os.path.join(BASE_DIR, "BACKUP_DATA_PROTECTION_MATRIX.csv")
DOCX_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.3_Protect_Recovery_Data.docx")
HTML_PATH = os.path.join(BASE_DIR, "Appraiso_CIS_11.3_Protect_Recovery_Data.html")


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
    r_title = p_title.add_run("CIS 11.3: Protect Recovery Data (SOP)")
    r_title.font.size = Pt(20)
    r_title.font.bold = True
    r_title.font.color.rgb = navy

    p_sub = doc.add_paragraph()
    p_sub.paragraph_format.space_after = Pt(12)
    r_sub = p_sub.add_run(
        "Cryptographic Encryption Standards, IAM Access Isolation, Zero Public Access & Immutability\n"
        "CIS Critical Security Controls v8 / v8.1 - Safeguard 11.3 (Implementation Group 1)"
    )
    r_sub.font.size = Pt(10.5)
    r_sub.font.italic = True
    r_sub.font.color.rgb = slate

    add_styled_table(
        doc,
        ["Document Attribute", "Specification"],
        [
            ("Document Identifier", "POL-SEC-CIS-11.3 (Version 1.0.0)"),
            ("Target Scope", "All Backup Targets & Repositories across DEV (newaiproject-510015), NPD, QA, PROD"),
            ("Effective & Next Review", "Effective: November 13, 2026 | Next Mandatory Annual Review: November 13, 2027"),
            ("Implementation Method", "Method A: Day-1 Infrastructure as Code (Terraform Security Baseline)"),
            ("Approval Status", "APPROVED & ACTIVE (Cycle 1 Baseline Ratified)"),
        ],
        col_widths=[2.1, 5.0],
    )

    add_heading(doc, "1. Executive Summary & CIS 11.3 Mandate")
    doc.add_paragraph(
        "CIS Safeguard 11.3 mandates that recovery data must be protected with controls equivalent to or stronger "
        "than live production data. Appraiso satisfies this requirement through four security pillars: "
        "(1) FIPS 140-2 AES-256 encryption at rest and TLS 1.2+ in transit, (2) Strict IAM separation of duties "
        "denying application runtime identities delete/admin rights on backups, (3) Mandatory public_access_prevention "
        "and uniform bucket-level access on all recovery buckets, and (4) Tamper-proof object versioning, soft-delete, "
        "and cryptographic integrity verification."
    )

    add_heading(doc, "2. Cryptographic Security Standards")
    add_styled_table(
        doc,
        ["Storage Engine", "Encryption at Rest", "Encryption in Transit", "Perimeter Protection", "Integrity Safeguard"],
        [
            ("Cloud SQL Backups", "AES-256 (TDE / GMEK)", "TLS 1.2+ (SSL ENCRYPTED_ONLY)", "Private VPC Peering Only", "Continuous WAL Checksums + DBCC CHECKDB"),
            ("GCS Evidence Buckets", "AES-256 (GMEK / KMS)", "TLS 1.3 / 1.2 HTTPS", "Public Access Prevention Enforced", "Object Versioning + 7d Soft Delete + CRC32C"),
            ("Signed Audit PDF Reports", "AES-256 (GMEK / KMS)", "TLS 1.3 / 1.2 HTTPS", "Public Access Prevention Enforced", "Object Versioning + Retention Policy + MD5"),
            ("Qdrant GCE Disk Snapshots", "AES-256 Block Hypervisor", "Encrypted Google Backbone", "Internal VPC Only", "Snapshot Block-Level SHA-256 Integrity"),
            ("Secret Manager Secrets", "Cloud KMS AES-256 HSM", "TLS 1.2+ HTTPS", "GCP IAM Only", "Immutable Version History (Prior Versions Undeletable)"),
        ],
        col_widths=[1.5, 1.4, 1.4, 1.4, 1.5],
    )

    add_heading(doc, "3. Complete Backup Data Protection Matrix")
    matrix_table_rows = [
        (
            r["Backup_Asset_ID"],
            r["Appraiso_Target_Resource"],
            r["Encryption_At_Rest"],
            r["Encryption_In_Transit"],
            r["Public_Access_Prevention"],
            r["Allowed_Readers"],
            r["Denied_Operations"],
        )
        for r in matrix_rows
    ]
    add_styled_table(
        doc,
        ["ID", "Target Resource", "Enc Rest", "Enc Transit", "PAP", "Allowed Readers", "Denied Operations"],
        matrix_table_rows,
        col_widths=[0.8, 1.8, 0.9, 0.9, 0.7, 1.1, 1.0],
    )

    add_heading(doc, "4. Separation of Duties & IAM Restrictions")
    for bullet in [
        "Runtime Service Account Restriction: appraiso-backend-${ENV} is restricted to objectViewer and objectCreator; zero permission to delete objects or modify versions.",
        "Accidental Deletion Protection: Cloud SQL instances enforce deletion_protection = true in Terraform.",
        "Bucket Lockdown: Every recovery bucket enforces public_access_prevention = 'enforced' and uniform_bucket_level_access = true.",
        "Pre-Restore Clean-State Validation: Backups must be validated against malware / corruption before restoring to production.",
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
        f"<td><strong>{html.escape(r['Backup_Asset_ID'])}</strong></td>"
        f"<td>{html.escape(r['Appraiso_Target_Resource'])}</td>"
        f"<td>{html.escape(r['Backup_Storage_Type'])}</td>"
        f"<td>{html.escape(r['Encryption_At_Rest'])}</td>"
        f"<td>{html.escape(r['Encryption_In_Transit'])}</td>"
        f"<td>{html.escape(r['Public_Access_Prevention'])}</td>"
        f"<td>{html.escape(r['Allowed_Readers'])}</td>"
        f"<td>{html.escape(r['Denied_Operations'])}</td>"
        f"<td>{html.escape(r['Integrity_And_Immutability_Control'])}</td>"
        "</tr>"
        for r in matrix_rows
    )

    html_doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Appraiso CIS 11.3 - Protect Recovery Data (SOP)</title>
<style>
  body {{ font-family: 'Segoe UI', Arial, sans-serif; color: #1f2937; margin: 0; padding: 32px; background: #f8fafc; }}
  .container {{ max-width: 1200px; margin: 0 auto; background: #ffffff; padding: 36px 42px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.06); }}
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
  <h1>CIS 11.3: Protect Recovery Data (SOP)</h1>
  <div class="subtitle">CIS Critical Security Controls v8 / v8.1 — Safeguard 11.3 (Implementation Group 1)</div>

  <table>
    <tr><th style="width:28%;">Document Attribute</th><th>Value</th></tr>
    <tr><td><strong>Document ID &amp; Version</strong></td><td><code>POL-SEC-CIS-11.3</code> (v1.0.0)</td></tr>
    <tr><td><strong>Target Scope</strong></td><td>All Backup Targets &amp; Repositories (DEV <code>newaiproject-510015</code>, NPD, QA, PROD)</td></tr>
    <tr><td><strong>Cryptographic Standards</strong></td><td>FIPS 140-2 AES-256 at Rest | TLS 1.2+ &amp; SSL ENCRYPTED_ONLY in Transit</td></tr>
    <tr><td><strong>Access Controls</strong></td><td>Least-Privilege IAM (Runtime SA has ZERO delete rights on recovery stores)</td></tr>
    <tr><td><strong>Perimeter &amp; Immutability</strong></td><td>PAP=enforced, UBLA=true, Object Versioning, 7-Day Soft Delete</td></tr>
    <tr><td><strong>Approval Status</strong></td><td><span class="badge-pass">APPROVED &amp; ACTIVE (CYCLE 1 BASELINE)</span></td></tr>
  </table>

  <h2>1. Cryptographic Security &amp; Perimeter Standards</h2>
  <table>
    <tr><th>Storage Target</th><th>Encryption at Rest</th><th>Encryption in Transit</th><th>Public Access Prevention</th><th>Integrity Controls</th></tr>
    <tr><td><strong>Cloud SQL Backups</strong></td><td>AES-256 (TDE / GMEK)</td><td>TLS 1.2+ (SSL ENCRYPTED_ONLY)</td><td>Private VPC Peering Only</td><td>Continuous WAL Checksums + DBCC CHECKDB</td></tr>
    <tr><td><strong>Evidence Buckets</strong></td><td>AES-256 (GMEK / KMS)</td><td>TLS 1.3 / 1.2 HTTPS</td><td>Enforced</td><td>Object Versioning + 7d Soft Delete + CRC32C</td></tr>
    <tr><td><strong>Signed Audit Reports</strong></td><td>AES-256 (GMEK / KMS)</td><td>TLS 1.3 / 1.2 HTTPS</td><td>Enforced</td><td>Object Versioning + Retention Policy + MD5</td></tr>
    <tr><td><strong>Qdrant Disk Snapshots</strong></td><td>AES-256 Hypervisor Block</td><td>Google Encrypted Private Backbone</td><td>Internal VPC Only</td><td>Snapshot Block-Level SHA-256 Checksums</td></tr>
    <tr><td><strong>Secret Manager Secrets</strong></td><td>Cloud KMS AES-256 HSM</td><td>TLS 1.2+ HTTPS</td><td>GCP IAM Only</td><td>Immutable Prior Versions</td></tr>
  </table>

  <h2>2. Complete Backup Data Protection Matrix</h2>
  <table>
    <tr><th>ID</th><th>Target Resource</th><th>Storage Type</th><th>Enc Rest</th><th>Enc Transit</th><th>PAP</th><th>Allowed Readers</th><th>Denied Operations</th><th>Integrity</th></tr>
    {rows_html}
  </table>

  <h2>3. Separation of Duties &amp; Least Privilege</h2>
  <ul>
    <li><strong>Runtime SA Restrictions:</strong> <code>appraiso-backend-${{ENV}}</code> is restricted to <code>roles/storage.objectViewer</code> and <code>roles/storage.objectCreator</code>; zero permission to delete objects or modify versions.</li>
    <li><strong>Deletion Protection:</strong> Cloud SQL instances enforce <code>deletion_protection = true</code>.</li>
    <li><strong>Bucket Lockdown:</strong> Every recovery bucket enforces <code>public_access_prevention = "enforced"</code> and <code>uniform_bucket_level_access = true</code>.</li>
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
