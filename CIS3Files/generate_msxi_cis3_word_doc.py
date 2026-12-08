import re
from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

MD_PATH = Path(__file__).parent / "MSXI_CIS3_ALIGNMENT_AND_APPROVAL_DOCUMENT.md"
DOCX_PATH = Path(__file__).parent / "MSXI_CIS3_ALIGNMENT_AND_APPROVAL_DOCUMENT.docx"


def set_cell_shading(cell, fill_hex: str):
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    cell._tc.get_or_add_tcPr().append(shading)


def set_table_borders(table):
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        '<w:top w:val="single" w:sz="4" w:space="0" w:color="D0D7DE"/>'
        '<w:bottom w:val="single" w:sz="4" w:space="0" w:color="D0D7DE"/>'
        '<w:left w:val="single" w:sz="4" w:space="0" w:color="D0D7DE"/>'
        '<w:right w:val="single" w:sz="4" w:space="0" w:color="D0D7DE"/>'
        '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="D0D7DE"/>'
        '<w:insideV w:val="single" w:sz="4" w:space="0" w:color="D0D7DE"/>'
        '</w:tblBorders>'
    )
    tblPr.append(borders)


def add_formatted_runs(p, text: str, base_color=None):
    parts = re.split(r'(\*\*.*?\*\*|`.*?`)', text)
    for part in parts:
        if not part:
            continue
        if part.startswith("**") and part.endswith("**"):
            run = p.add_run(part[2:-2])
            run.bold = True
            if base_color:
                run.font.color.rgb = base_color
        elif part.startswith("`") and part.endswith("`"):
            run = p.add_run(part[1:-1])
            run.font.name = "Consolas"
            run.font.size = Pt(9.5)
            run.font.color.rgb = RGBColor(0x1F, 0x29, 0x37)
        else:
            run = p.add_run(part)
            if base_color:
                run.font.color.rgb = base_color


def add_callout_box(doc, lines: list[str], is_red: bool):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = tbl.cell(0, 0)
    fill = "FDE8E8" if is_red else "ECFDF5"
    border_color = "DC2626" if is_red else "16A34A"
    title_color = RGBColor(0xB9, 0x1C, 0x1C) if is_red else RGBColor(0x15, 0x80, 0x3D)

    set_cell_shading(cell, fill)
    tcPr = cell._tc.get_or_add_tcPr()
    tcBorders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'<w:top w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:bottom w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:left w:val="single" w:sz="24" w:space="0" w:color="{border_color}"/>'
        f'<w:right w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        '</w:tcBorders>'
    )
    tcPr.append(tcBorders)

    for idx, line in enumerate(lines):
        p = cell.paragraphs[0] if idx == 0 else cell.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(2)
        clean = line.lstrip("> ").strip()
        if clean.startswith("* "):
            clean = "• " + clean[2:]
        add_formatted_runs(p, clean, base_color=title_color if idx == 0 else None)

    doc.add_paragraph().paragraph_format.space_after = Pt(4)


def add_markdown_table(doc, table_lines: list[str]):
    rows = []
    for line in table_lines:
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        rows.append(cells)

    if len(rows) < 2:
        return
    # Skip separator row (---)
    data_rows = [rows[0]] + rows[2:]
    num_cols = len(data_rows[0])

    tbl = doc.add_table(rows=len(data_rows), cols=num_cols)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(tbl)

    for r_idx, row in enumerate(data_rows):
        for c_idx in range(min(num_cols, len(row))):
            cell = tbl.cell(r_idx, c_idx)
            if r_idx == 0:
                set_cell_shading(cell, "1E3A5F")
            elif r_idx % 2 == 1:
                set_cell_shading(cell, "F8FAFC")

            cell_text = row[c_idx].replace("<br>", "\n")
            lines = cell_text.split("\n")
            for l_idx, l_text in enumerate(lines):
                p = cell.paragraphs[0] if l_idx == 0 else cell.add_paragraph()
                p.paragraph_format.space_before = Pt(2)
                p.paragraph_format.space_after = Pt(2)
                if r_idx == 0:
                    run = p.add_run(l_text.replace("**", ""))
                    run.bold = True
                    run.font.size = Pt(9.5)
                    run.font.color.rgb = RGBColor(0xFF, 0xFF, 0xFF)
                else:
                    add_formatted_runs(p, l_text)
                    for run in p.runs:
                        run.font.size = Pt(9)

    doc.add_paragraph().paragraph_format.space_after = Pt(4)


def main():
    doc = Document()
    style = doc.styles["Normal"]
    style.font.name = "Calibri"
    style.font.size = Pt(10.5)

    for section in doc.sections:
        section.top_margin = Inches(0.75)
        section.bottom_margin = Inches(0.75)
        section.left_margin = Inches(0.75)
        section.right_margin = Inches(0.75)

    lines = MD_PATH.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()

        if not stripped or stripped == "---":
            i += 1
            continue

        # Table block
        if stripped.startswith("|"):
            t_lines = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                t_lines.append(lines[i])
                i += 1
            add_markdown_table(doc, t_lines)
            continue

        # Callout block
        if stripped.startswith(">"):
            c_lines = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                c_lines.append(lines[i])
                i += 1
            is_red = any("🔴" in l or "MSXI ACTION" in l for l in c_lines)
            add_callout_box(doc, c_lines, is_red=is_red)
            continue

        # Headings
        if stripped.startswith("# "):
            p = doc.add_heading(stripped[2:], level=0)
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        elif stripped.startswith("## "):
            doc.add_heading(stripped[3:], level=1)
        elif stripped.startswith("### "):
            doc.add_heading(stripped[4:], level=2)
        elif stripped.startswith("* ") or stripped.startswith("- "):
            p = doc.add_paragraph(style="List Bullet")
            add_formatted_runs(p, stripped[2:])
        elif line.startswith("  * ") or line.startswith("  - "):
            p = doc.add_paragraph(style="List Bullet 2")
            add_formatted_runs(p, stripped[2:])
        else:
            p = doc.add_paragraph()
            add_formatted_runs(p, stripped)

        i += 1

    doc.save(DOCX_PATH)
    print(f"Saved: {DOCX_PATH}")


if __name__ == "__main__":
    main()
