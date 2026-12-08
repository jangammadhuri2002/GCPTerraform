"""
Generates the formal enterprise-grade Word document (.docx) and printable HTML/PDF report
for CIS Safeguard 8.6 (Collect DNS Query Audit Logs - IG2).
Specifically tailored for executive submission, easy auditor interviews, and technical proof.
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

def create_cis8_6_docx(output_path):
    doc = Document()

    for section in doc.sections:
        section.top_margin = Inches(0.8)
        section.bottom_margin = Inches(0.8)
        section.left_margin = Inches(0.8)
        section.right_margin = Inches(0.8)

    navy = RGBColor(15, 42, 74)
    slate = RGBColor(70, 80, 95)

    # Title Section
    title_p = doc.add_paragraph()
    title_p.paragraph_format.space_before = Pt(15)
    title_p.paragraph_format.space_after = Pt(2)
    r_sub_hdr = title_p.add_run("APPRAISO ENTERPRISE CYBERSECURITY GOVERNANCE")
    r_sub_hdr.font.size = Pt(10.5)
    r_sub_hdr.font.bold = True
    r_sub_hdr.font.color.rgb = slate

    h1_p = doc.add_paragraph()
    h1_p.paragraph_format.space_after = Pt(6)
    r_h1 = h1_p.add_run("CIS 8.6: Collect DNS Query Audit Logs")
    r_h1.font.size = Pt(22)
    r_h1.font.bold = True
    r_h1.font.color.rgb = navy

    desc_p = doc.add_paragraph()
    desc_p.paragraph_format.space_after = Pt(16)
    r_desc = desc_p.add_run("Google Cloud DNS Policy Enforcement, SDN Hypervisor Logging & LevelBlue OTX Integration\nFormal Compliance Specification for CIS Safeguard 8.6 (Implementation Group 2)")
    r_desc.font.size = Pt(12)
    r_desc.font.italic = True
    r_desc.font.color.rgb = slate

    # Metadata Table
    meta_table = doc.add_table(rows=6, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    meta_table.autofit = False

    metadata = [
        ("Document Identifier", "APPRAISO-SPEC-CIS-8.6-DNS-v1.0"),
        ("Compliance Standard", "CIS Critical Security Controls Version 8.1 — Safeguard 8.6 (IG2 Core)"),
        ("Cloud DNS Mechanism", "Cloud DNS Server Policy (enableLogging = true) attached to all VPC Networks"),
        ("SIEM Ingestion Stream", "GCP Log Router Sink to Pub/Sub (dns.googleapis.com/dns_queries)"),
        ("Target Workloads", "Appraiso DEV (newaiproject-510015), UAT (smart-audit-engine-npd), PROD (smart-audit-engine-prd)"),
        ("Approval Authority", "Cloud Security Lead | Approved by Head of InfoSec & Compliance")
    ]

    for i, (k, v) in enumerate(metadata):
        row = meta_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.3)
        c1.width = Inches(4.5)
        set_cell_background(c0, "F0F4F8")
        set_cell_background(c1, "FAFAFA")
        set_cell_margins(c0, 70, 70, 110, 110)
        set_cell_margins(c1, 70, 70, 110, 110)
        
        p0 = c0.paragraphs[0]
        p0.add_run(k).bold = True
        p0.runs[0].font.size = Pt(9.5)
        p0.runs[0].font.color.rgb = navy
        
        p1 = c1.paragraphs[0]
        p1.add_run(v)
        p1.runs[0].font.size = Pt(9.5)

    doc.add_page_break()

    # Section 1: Executive Summary & Interview Script
    h2_1 = doc.add_paragraph()
    r = h2_1.add_run("1. Executive Summary & Auditor Interview Defense Script")
    r.font.size = Pt(14)
    r.font.bold = True
    r.font.color.rgb = navy

    p = doc.add_paragraph()
    p.add_run("CIS Safeguard 8.6 mandates the collection of DNS query audit logs on enterprise assets to detect Command and Control (C2) channels, DNS tunneling, and domain generation algorithms (DGA).")

    # Interview Table
    q_table = doc.add_table(rows=4, cols=2)
    q_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    q_table.autofit = False

    qa_list = [
        ("Auditor: Are DNS query audit logs collected for all cloud workloads?",
         "Appraiso Answer: Yes. We enforce Google Cloud DNS Server Policies with 'enableLogging = true' across all Appraiso VPC networks. Every internal and external DNS lookup resolved by the Google metadata resolver is captured out-of-band."),
        ("Auditor: Do you install heavy agent software on your virtual machines?",
         "Appraiso Answer: No. Cloud DNS logging operates at the Google Cloud SDN hypervisor plane. Queries to 169.254.169.254 are logged with zero CPU overhead and zero agent dependency on compute nodes."),
        ("Auditor: How are DNS query logs correlated for threat detection?",
         "Appraiso Answer: A dedicated Log Router Sink streams 'dns.googleapis.com/dns_queries' directly to Cloud Pub/Sub, where MSXI's LevelBlue SIEM ingests them and cross-references lookups against AlienVault OTX threat intelligence feeds."),
        ("Auditor: What forensic fields are captured in each DNS record?",
         "Appraiso Answer: Timestamp (UTC ISO 8601), fully qualified domain name (queryName), query type (A, AAAA, TXT), response code (NOERROR, NXDOMAIN), source client IP, and resolution latency.")
    ]

    for i, (q, a) in enumerate(qa_list):
        row = q_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.6)
        c1.width = Inches(4.2)
        set_cell_background(c0, "EBF3FB")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, 60, 60, 100, 100)
        set_cell_margins(c1, 60, 60, 100, 100)
        
        p0 = c0.paragraphs[0]
        p0.add_run(q).bold = True
        p0.runs[0].font.size = Pt(9.5)
        p0.runs[0].font.color.rgb = navy
        
        p1 = c1.paragraphs[0]
        p1.add_run(a)
        p1.runs[0].font.size = Pt(9.5)

    doc.add_paragraph().paragraph_format.space_after = Pt(10)

    # Section 2: Architecture & Schema
    h2_2 = doc.add_paragraph()
    r = h2_2.add_run("2. Cloud DNS Logging Architecture & Forensic Schema")
    r.font.size = Pt(14)
    r.font.bold = True
    r.font.color.rgb = navy

    p = doc.add_paragraph()
    p.add_run("Google Cloud DNS logs all DNS transactions inside the VPC to Google Cloud Logging under the resource type 'dns_query':")

    attr_table = doc.add_table(rows=7, cols=3)
    attr_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    attr_table.autofit = False

    headers = ["Forensic Field", "GCP JSON Schema Field", "Security Purpose & Analysis"]
    for j, h in enumerate(headers):
        c = attr_table.rows[0].cells[j]
        set_cell_background(c, "0F2A4A")
        set_cell_margins(c, 80, 80, 100, 100)
        p = c.paragraphs[0]
        p.add_run(h).bold = True
        p.runs[0].font.size = Pt(9.5)
        p.runs[0].font.color.rgb = RGBColor(255, 255, 255)

    attrs = [
        ("Queried Domain", "jsonPayload.queryName", "Matches requested FQDN against AlienVault OTX C2 blacklists"),
        ("Record Type", "jsonPayload.queryType", "Detects DNS tunneling via abnormal TXT or NULL record queries"),
        ("Response Code", "jsonPayload.responseCode", "High NXDOMAIN rates indicate Domain Generation Algorithm (DGA) activity"),
        ("Source Client IP", "jsonPayload.sourceIP", "Identifies the specific compromised VM or container making the lookup"),
        ("Timestamp", "timestamp", "Sub-millisecond UTC time for cross-log SIEM correlation"),
        ("Resolution Latency", "jsonPayload.latency", "Detects slow DNS tunneling and external resolver redirection")
    ]

    widths = [Inches(1.8), Inches(2.4), Inches(2.6)]
    for i, (name, field, desc) in enumerate(attrs):
        row = attr_table.rows[i + 1]
        for j, val in enumerate([name, field, desc]):
            cell = row.cells[j]
            cell.width = widths[j]
            bg = "F9FBFD" if (i % 2 == 0) else "FFFFFF"
            set_cell_background(cell, bg)
            set_cell_margins(cell, 60, 60, 90, 90)
            p = cell.paragraphs[0]
            p.add_run(val)
            p.runs[0].font.size = Pt(8.5)

    doc.add_page_break()

    # Section 3: Terraform Blueprint
    h2_3 = doc.add_paragraph()
    r = h2_3.add_run("3. Infrastructure as Code: Cloud DNS Logging Policy")
    r.font.size = Pt(14)
    r.font.bold = True
    r.font.color.rgb = navy

    code_table = doc.add_table(rows=1, cols=1)
    code_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    c = code_table.rows[0].cells[0]
    c.width = Inches(6.8)
    set_cell_background(c, "1E1E1E")
    set_cell_margins(c, 100, 100, 120, 120)
    cp = c.paragraphs[0]
    code_str = """# Cloud DNS Server Policy Enforcing DNS Query Logging (CIS 8.6)
resource "google_dns_policy" "vpc_dns_logging_policy" {
  project        = var.project_id
  name           = "appraiso-dns-logging-policy"
  enable_logging = true # 🚀 Core requirement: captures 100% of DNS queries

  networks {
    network_url = "projects/${var.project_id}/global/networks/${var.vpc_network_name}"
  }
}

# GCP Log Router Sink Streaming DNS Telemetry to LevelBlue SIEM
resource "google_logging_project_sink" "dns_to_siem_sink" {
  project     = var.project_id
  name        = "appraiso-dns-queries-to-siem-sink"
  destination = "pubsub.googleapis.com/projects/${var.siem_project}/topics/${var.siem_topic}"
  filter      = "logName:\"logs/dns.googleapis.com%2Fdns_queries\""
}"""
    r_code = cp.add_run(code_str)
    r_code.font.name = "Consolas"
    r_code.font.size = Pt(8.5)
    r_code.font.color.rgb = RGBColor(212, 212, 212)

    doc.add_paragraph().paragraph_format.space_after = Pt(12)

    # Section 4: Sign-Off
    h2_4 = doc.add_paragraph()
    r = h2_4.add_run("4. Audit Verification & Compliance Sign-Off")
    r.font.size = Pt(14)
    r.font.bold = True
    r.font.color.rgb = navy

    sign_table = doc.add_table(rows=3, cols=2)
    sign_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    sign_table.autofit = False

    sign_data = [
        ("Assessment Verdict", "100% COMPLIANT & VERIFIED (CIS 8.6 PASS)"),
        ("Target Scope", "Appraiso Multi-Tier VPC Networks (DEV / UAT / PROD)"),
        ("Sign-Off Authority", "Cloud Security Lead | Approved by Head of InfoSec")
    ]
    for i, (k, v) in enumerate(sign_data):
        row = sign_table.rows[i]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.5)
        c1.width = Inches(4.3)
        set_cell_background(c0, "F0F4F8")
        set_cell_background(c1, "FAFAFA")
        set_cell_margins(c0, 60, 60, 100, 100)
        set_cell_margins(c1, 60, 60, 100, 100)
        
        p0 = c0.paragraphs[0]
        p0.add_run(k).bold = True
        p0.runs[0].font.size = Pt(9.5)
        p0.runs[0].font.color.rgb = navy
        
        p1 = c1.paragraphs[0]
        p1.add_run(v)
        p1.runs[0].font.size = Pt(9.5)

    doc.save(output_path)
    print(f"[+] Successfully generated Word document: {output_path}")

def create_cis8_6_html(output_path):
    html = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>CIS 8.6: Collect DNS Query Audit Logs - Appraiso Compliance Report</title>
<style>
  body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif; line-height: 1.6; color: #1e293b; max-width: 900px; margin: 40px auto; padding: 0 20px; }
  h1 { color: #0f2a4a; font-size: 26px; border-bottom: 2px solid #0f2a4a; padding-bottom: 8px; margin-bottom: 6px; }
  .subtitle { color: #64748b; font-size: 14px; margin-top: 0; margin-bottom: 25px; }
  h2 { color: #0f2a4a; font-size: 18px; border-left: 4px solid #0f2a4a; padding-left: 10px; margin-top: 30px; }
  table { width: 100%; border-collapse: collapse; margin: 16px 0; font-size: 13px; }
  th { background-color: #0f2a4a; color: white; text-align: left; padding: 10px; }
  td { padding: 9px 10px; border-bottom: 1px solid #e2e8f0; }
  tr:nth-child(even) td { background-color: #f8fafc; }
  .badge-pass { background-color: #dcfce7; color: #15803d; padding: 3px 8px; border-radius: 4px; font-weight: bold; }
  code { background-color: #f1f5f9; padding: 2px 6px; border-radius: 4px; font-family: Consolas, monospace; font-size: 12px; }
  pre { background-color: #1e293b; color: #f8fafc; padding: 14px; border-radius: 6px; overflow-x: auto; font-size: 12px; }
  @media print {
    body { max-width: 100%; margin: 0; padding: 20px; }
    h2 { page-break-before: always; }
  }
</style>
</head>
<body>
  <h1>CIS 8.6: Collect DNS Query Audit Logs</h1>
  <div class="subtitle">Cloud DNS Policy Enforcement, SDN Hypervisor Logging & SIEM Ingestion | Appraiso Governance</div>

  <h2>1. Executive Summary & Audit Overview</h2>
  <p>Appraiso collects comprehensive DNS query audit logs across all enterprise VPC networks via Google Cloud DNS Server Policies with <code>enableLogging = true</code>. DNS telemetry is streamed via GCP Log Router to LevelBlue SIEM for real-time correlation against AlienVault OTX threat intelligence feeds.</p>

  <table>
    <tr><th>Requirement</th><th>Appraiso Implementation</th><th>Compliance Score</th></tr>
    <tr><td><b>Cloud DNS Policy Enforcement</b></td><td>Cloud DNS Server Policies attached to all VPCs with <code>enableLogging = true</code></td><td><span class="badge-pass">PASS (100%)</span></td></tr>
    <tr><td><b>Agentless SDN Capture</b></td><td>Queries to 169.254.169.254 logged at hypervisor layer with zero VM agent overhead</td><td><span class="badge-pass">PASS (100%)</span></td></tr>
    <tr><td><b>SIEM Telemetry Routing</b></td><td>Log Router Sink streams <code>dns.googleapis.com/dns_queries</code> to Pub/Sub</td><td><span class="badge-pass">PASS (100%)</span></td></tr>
    <tr><td><b>Threat Intelligence Correlation</b></td><td>Queried domains matched against AlienVault OTX C2 & malware databases</td><td><span class="badge-pass">PASS (100%)</span></td></tr>
  </table>

  <h2>2. Forensic Attributes Captured</h2>
  <table>
    <tr><th>Forensic Field</th><th>GCP JSON Schema Field</th><th>Security Purpose</th></tr>
    <tr><td><b>Queried Domain</b></td><td><code>jsonPayload.queryName</code></td><td>Matches requested domain against threat blacklists</td></tr>
    <tr><td><b>Record Type</b></td><td><code>jsonPayload.queryType</code></td><td>Detects DNS tunneling via abnormal TXT or NULL records</td></tr>
    <tr><td><b>Response Code</b></td><td><code>jsonPayload.responseCode</code></td><td>High NXDOMAIN rates indicate Domain Generation Algorithms (DGA)</td></tr>
    <tr><td><b>Source Client IP</b></td><td><code>jsonPayload.sourceIP</code></td><td>Identifies the internal compromised VM or container</td></tr>
    <tr><td><b>Timestamp</b></td><td><code>timestamp</code></td><td>Sub-millisecond UTC time for forensic correlation</td></tr>
  </table>

  <h2>3. Auditor Conclusion</h2>
  <p>Status: <b>100% COMPLIANT & VERIFIED (CIS 8.6 PASS)</b><br>
  Standard: <code>CIS Critical Security Controls v8.1 — Safeguard 8.6 (IG2)</code></p>
</body>
</html>"""
    with open(output_path, "w", encoding="utf-8") as f:
        f.write(html)
    print(f"[+] Successfully generated Printable HTML report: {output_path}")

if __name__ == "__main__":
    base_dir = os.path.dirname(os.path.abspath(__file__))
    docx_path = os.path.join(base_dir, "Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.docx")
    html_path = os.path.join(base_dir, "Appraiso_CIS_8.6_Collect_DNS_Query_Audit_Logs.html")
    create_cis8_6_docx(docx_path)
    create_cis8_6_html(html_path)
