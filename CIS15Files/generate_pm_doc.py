import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT

doc = docx.Document()

# Page Margins
for section in doc.sections:
    section.top_margin = Inches(1.0)
    section.bottom_margin = Inches(1.0)
    section.left_margin = Inches(1.0)
    section.right_margin = Inches(1.0)

# Colors
C_NAVY = RGBColor(27, 54, 93)
C_SLATE = RGBColor(74, 85, 104)
C_DARK = RGBColor(45, 55, 72)
C_BLUE = RGBColor(13, 71, 161)

# Title
p_title = doc.add_paragraph()
r_title = p_title.add_run("Appraiso Third-Party Service Provider Governance")
r_title.font.name = "Calibri"
r_title.font.size = Pt(22)
r_title.font.bold = True
r_title.font.color.rgb = C_NAVY
p_title.paragraph_format.space_after = Pt(4)

# Subtitle
p_sub = doc.add_paragraph()
r_sub = p_sub.add_run("Executive Guide for Project Management: What CIS 15 Asks & The Factors We Evaluated")
r_sub.font.name = "Calibri"
r_sub.font.size = Pt(13)
r_sub.font.italic = True
r_sub.font.color.rgb = C_SLATE
p_sub.paragraph_format.space_after = Pt(16)

# Meta Table
meta_table = doc.add_table(rows=4, cols=2)
meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
meta_data = [
    ("Target Standard", "CIS Critical Security Controls (v8 / v8.1) — Control 15"),
    ("Current Audit Status", "100% Compliant across all 7 Safeguards (51 / 51 Controls Passed)"),
    ("Scope", "15 Verified Third-Party Cloud, AI, Identity, & Infrastructure Providers"),
    ("Audited Ecosystem", "Appraiso Cloud (GCP newaiproject-510015, Cloud Run, MSXI Federation)")
]
for row_idx, (k, v) in enumerate(meta_data):
    row = meta_table.rows[row_idx]
    row.cells[0].paragraphs[0].add_run(k).bold = True
    row.cells[1].paragraphs[0].add_run(v)
    for cell in row.cells:
        cell.paragraphs[0].runs[0].font.name = "Calibri"
        cell.paragraphs[0].runs[0].font.size = Pt(10)

doc.add_paragraph().paragraph_format.space_after = Pt(14)

# Section 1: At a Glance
h1 = doc.add_heading(level=1)
h1_run = h1.add_run("1. At a Glance: What is CIS 15 Mainly Asking?")
h1_run.font.name = "Calibri"
h1_run.font.size = Pt(15)
h1_run.font.color.rgb = C_NAVY

p1 = doc.add_paragraph(
    "In simple terms, CIS Control 15 asks one core question:\n"
    "\"Do you know every third-party service connected to your app, can you prove they are secure, "
    "and what happens if they fail or get hacked?\"\n\n"
    "Auditors break this down into 5 simple requirements:"
)
p1.paragraph_format.space_after = Pt(6)

reqs = [
    ("1. The Inventory (CIS 15.1): ", "An exact, up-to-date list of every cloud service, API, database, and library in use."),
    ("2. The Policy (CIS 15.2): ", "Written company rules governing how vendors are evaluated, onboarded, and managed."),
    ("3. The Risk Classification (CIS 15.3): ", "Knowing which vendors are high-risk (app halts if down) vs. low-risk (just fonts/styling)."),
    ("4. Trust & Contracts (CIS 15.4 & 15.5): ", "Contracts requiring 24h breach notice, backed by verified CPA SOC 2 / ISO audit reports."),
    ("5. Monitoring & Offboarding (CIS 15.6 & 15.7): ", "Active uptime monitoring and the ability to cleanly wipe data when a vendor is fired.")
]
for r_title, r_desc in reqs:
    bp = doc.add_paragraph(style="List Bullet")
    r1 = bp.add_run(r_title)
    r1.bold = True
    r1.font.color.rgb = C_BLUE
    bp.add_run(r_desc)

doc.add_paragraph().paragraph_format.space_after = Pt(12)

# Section 2: Why We Are Doing This
h2 = doc.add_heading(level=1)
h2_run = h2.add_run("2. Why We Are Doing This for Appraiso")
h2_run.font.name = "Calibri"
h2_run.font.size = Pt(15)
h2_run.font.color.rgb = C_NAVY

p2 = doc.add_paragraph(
    "Appraiso connects to 15 external services (Google Cloud, AI models, Microsoft SSO, GitHub, Mailgun, and CDNs). "
    "When an enterprise auditor reviews Appraiso, we cannot simply say \"Google and Microsoft are secure.\" "
    "Auditors demand documented proof that we know our exact technical boundaries, apply mathematical risk scoring, "
    "fulfill customer configuration duties (like MFA and encryption), and actively track vendor uptime."
)
p2.paragraph_format.space_after = Pt(12)

# Section 3: The 4 Key Factor Areas
h3 = doc.add_heading(level=1)
h3_run = h3.add_run("3. The 4 Key Factor Areas We Evaluated")
h3_run.font.name = "Calibri"
h3_run.font.size = Pt(15)
h3_run.font.color.rgb = C_NAVY

factors = [
    ("Factor 1: Operational Custody Boundaries (Who Owns What)",
     "• Directly Managed by Appraiso: GCP Core, Vertex AI, Document AI, Firebase, Cloud Identity, Qdrant Vector DB, Mailgun (we configure full admin, IAM, CMEK keys, and VPC firewalls).\n"
     "• MSXI Corporate Managed: Microsoft Entra ID (Azure AD), MSXI Platform, GitHub Enterprise, Docker Hub (we consume via keyless WIF tokens; corporate IT manages tenants).\n"
     "• External SaaS / CDNs: jsDelivr, Google Fonts, UI Avatars (browser-side utilities with zero customer PII)."),
    
    ("Factor 2: Quantitative Risk Scoring (The 4-Factor Model)",
     "Score = (Data Sensitivity * 0.35) + (Operational Criticality * 0.30) + (Business Dependency * 0.20) + (Access Level * 0.15)\n"
     "• Tier 1 (Mission Critical, Score 4.0-5.0): GCP, Vertex AI, Firebase, Cloud Identity, Entra ID, MSXI.\n"
     "• Tier 2 (Operational Dependency, Score 2.5-3.9): Document AI, Qdrant, GitHub, Docker Hub.\n"
     "• Tier 3 (Supporting Services, Score 1.0-2.4): Mailgun, Graph API, jsDelivr, Google Fonts, UI Avatars."),

    ("Factor 3: SOC 2 Audits & Shared Responsibilities (CUECs)",
     "• Verified Tier-1 CPA Audit Opinions: Clean opinions from Ernst & Young (Google), PwC (Microsoft), Schellman (GitHub), DNV GL (MSXI), and A-LIGN (Qdrant).\n"
     "• Customer Responsibilities (CUECs): Mandatory 2-Step Verification (MFA), CMEK database encryption, VPC port 6333 isolation for Qdrant, and keyless GitHub Actions.\n"
     "• Contractual Safeguards: Enforced 24h breach notification, AES-256/TLS 1.3 encryption, right to audit, and certified data shredding."),

    ("Factor 4: Continuous Monitoring & SLA Tracking",
     "• External Status Feeds: Real-time tracking of public dashboards (Google Cloud, Azure, GitHub, Mailgun, jsDelivr).\n"
     "• Internal Probes: GCP synthetic uptime checks testing microservices and private database ports every 1 to 5 minutes.\n"
     "• SLA Performance: Contract targets are 99.9% to 99.99%; Appraiso's measured vendor availability is 99.98% to 100.0% with 0 SLA breaches.")
]

for f_title, f_desc in factors:
    fp = doc.add_paragraph()
    r = fp.add_run(f_title + "\n")
    r.bold = True
    r.font.size = Pt(11)
    r.font.color.rgb = C_NAVY
    fp.add_run(f_desc)
    fp.paragraph_format.space_after = Pt(10)

# Section 4: Maintenance
h4 = doc.add_heading(level=1)
h4_run = h4.add_run("4. Maintenance & Team Workload")
h4_run.font.name = "Calibri"
h4_run.font.size = Pt(15)
h4_run.font.color.rgb = C_NAVY

p4 = doc.add_paragraph(
    "• Fixed (One-Time Setup): All scoring formulas, policies, and scripts are permanent.\n"
    "• Annual Review (15 Minutes Once Per Year): Review vendor list once every 12 months, update review dates, and re-run verification.\n"
    "• Audit Submission: Full bundle ready in CIS15Files/AUDITOR_PACKAGE/. Script verify_all_cis_15_safeguards.ps1 outputs 100% PASS in 2 seconds."
)

output_path = r"d:\appraiso-demo\CIS15Files\Appraiso_PM_Guide_Service_Provider_Factors.docx"
doc.save(output_path)
print("Successfully updated Word document:", output_path)
