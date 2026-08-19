#!/usr/bin/env python3
"""Generate MathAnimals_PRD_FINAL.pdf from the markdown source."""

from __future__ import annotations

import re
import sys
from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    HRFlowable,
    PageBreak,
    Paragraph,
    Preformatted,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
)

ROOT = Path(__file__).resolve().parents[1]
MD_PATH = ROOT / "MathAnimals_PRD_FINAL.md"
PDF_PATH = ROOT / "MathAnimals_PRD_FINAL.pdf"
FONT_PATH = Path("/System/Library/Fonts/Supplemental/Arial Unicode.ttf")
if not FONT_PATH.exists():
    FONT_PATH = Path("/Library/Fonts/Arial Unicode.ttf")

FONT = "ArialUnicode"


def register_font() -> None:
    pdfmetrics.registerFont(TTFont(FONT, str(FONT_PATH)))


def clean(text: str) -> str:
    text = (
        text.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("—", "-")
        .replace("–", "-")
        .replace(""", '"')
        .replace(""", '"')
        .replace("'", "'")
    )
    text = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", text)
    text = re.sub(r"`([^`]+)`", r"<font face='Courier'>\1</font>", text)
    text = re.sub(r"\[([^\]]+)\]\([^\)]+\)", r"\1", text)
    return (
        text.replace("✅", "[x]")
        .replace("🔄", "[~]")
        .replace("❌", "[ ]")
        .replace("⭐", "*")
        .replace("🐰", "")
        .replace("🐸", "")
        .replace("🐱", "")
        .replace("🦁", "")
        .replace("🐘", "")
        .replace("🦊", "")
        .replace("🦉", "")
        .replace("🦄", "")
        .replace("🇬🇧", "EN")
        .replace("🇮🇱", "HE")
    )


def build_styles():
    base = getSampleStyleSheet()
    return {
        "title": ParagraphStyle(
            "Title",
            parent=base["Heading1"],
            fontName=FONT,
            fontSize=18,
            leading=22,
            textColor=colors.HexColor("#5B2C83"),
            spaceAfter=8,
        ),
        "h2": ParagraphStyle(
            "H2",
            parent=base["Heading2"],
            fontName=FONT,
            fontSize=13,
            leading=16,
            textColor=colors.HexColor("#118AB2"),
            spaceBefore=10,
            spaceAfter=6,
        ),
        "h3": ParagraphStyle(
            "H3",
            parent=base["Heading3"],
            fontName=FONT,
            fontSize=11,
            leading=14,
            textColor=colors.HexColor("#2D1B4E"),
            spaceBefore=8,
            spaceAfter=4,
        ),
        "body": ParagraphStyle(
            "Body",
            parent=base["BodyText"],
            fontName=FONT,
            fontSize=9,
            leading=12,
            alignment=TA_LEFT,
            spaceAfter=4,
        ),
        "quote": ParagraphStyle(
            "Quote",
            parent=base["BodyText"],
            fontName=FONT,
            fontSize=8.5,
            leading=11,
            textColor=colors.grey,
            leftIndent=8,
            spaceAfter=4,
        ),
        "code": ParagraphStyle(
            "Code",
            parent=base["Code"],
            fontName=FONT,
            fontSize=7.5,
            leading=9,
            backColor=colors.HexColor("#F0F4F8"),
            leftIndent=6,
            rightIndent=6,
            spaceAfter=6,
        ),
        "bullet": ParagraphStyle(
            "Bullet",
            parent=base["BodyText"],
            fontName=FONT,
            fontSize=9,
            leading=12,
            leftIndent=12,
            bulletIndent=0,
            spaceAfter=2,
        ),
    }


def is_table_row(line: str) -> bool:
    s = line.strip()
    return s.startswith("|") and s.endswith("|")


def is_separator_row(line: str) -> bool:
    s = line.strip().strip("|").strip()
    return bool(s) and all(ch in "-:| " for ch in s)


def parse_table(lines: list[str], start: int) -> tuple[list[list[str]], int]:
    rows: list[list[str]] = []
    i = start
    while i < len(lines) and is_table_row(lines[i]):
        if not is_separator_row(lines[i]):
            row = [clean(c.strip()) for c in lines[i].strip().strip("|").split("|")]
            rows.append(row)
        i += 1
    return rows, i


def make_table(rows: list[list[str]], styles) -> Table | Spacer:
    if not rows:
        return Spacer(1, 4)
    cols = max(len(r) for r in rows)
    data = [r + [""] * (cols - len(r)) for r in rows]
    para_rows = [[Paragraph(cell, styles["body"]) for cell in row] for row in data]
    col_w = (A4[0] - 28 * mm) / cols
    table = Table(para_rows, colWidths=[col_w] * cols, repeatRows=1)
    table.setStyle(
        TableStyle(
            [
                ("FONT", (0, 0), (-1, -1), FONT, 8),
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#5B2C83")),
                ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
                ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#F5F7FA")]),
                ("GRID", (0, 0), (-1, -1), 0.25, colors.HexColor("#D0D7DE")),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("LEFTPADDING", (0, 0), (-1, -1), 4),
                ("RIGHTPADDING", (0, 0), (-1, -1), 4),
                ("TOPPADDING", (0, 0), (-1, -1), 3),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 3),
            ]
        )
    )
    return table


def md_to_story(md_text: str, styles) -> list:
    story: list = []
    lines = md_text.splitlines()
    i = 0
    in_code = False
    code_buf: list[str] = []

    while i < len(lines):
        raw = lines[i].rstrip()

        if raw.strip().startswith("```"):
            if in_code:
                story.append(Preformatted("\n".join(code_buf), styles["code"]))
                code_buf = []
                in_code = False
            else:
                in_code = True
            i += 1
            continue

        if in_code:
            code_buf.append(raw)
            i += 1
            continue

        if not raw.strip():
            story.append(Spacer(1, 4))
            i += 1
            continue

        if raw.strip() == "---":
            story.append(Spacer(1, 4))
            story.append(HRFlowable(width="100%", thickness=0.5, color=colors.lightgrey))
            story.append(Spacer(1, 6))
            i += 1
            continue

        if is_table_row(raw):
            rows, i = parse_table(lines, i)
            story.append(make_table(rows, styles))
            story.append(Spacer(1, 6))
            continue

        if raw.startswith("# "):
            story.append(Paragraph(clean(raw[2:]), styles["title"]))
            i += 1
            continue
        if raw.startswith("## "):
            story.append(Paragraph(clean(raw[3:]), styles["h2"]))
            i += 1
            continue
        if raw.startswith("### "):
            story.append(Paragraph(clean(raw[4:]), styles["h3"]))
            i += 1
            continue
        if raw.startswith("> "):
            story.append(Paragraph(clean(raw[2:]), styles["quote"]))
            i += 1
            continue

        m = re.match(r"^(\s*)[-*] \[([ x~\-])\] (.+)$", raw)
        if m:
            mark = {"x": "[x]", "~": "[~]", "-": "[ ]"}.get(m.group(2), "[ ]")
            story.append(Paragraph(f"{mark} {clean(m.group(3))}", styles["bullet"]))
            i += 1
            continue

        m = re.match(r"^(\s*)[-*] (.+)$", raw)
        if m:
            story.append(Paragraph(f"• {clean(m.group(2))}", styles["bullet"]))
            i += 1
            continue

        m = re.match(r"^(\d+)\.\s+(.+)$", raw)
        if m:
            story.append(Paragraph(f"{m.group(1)}. {clean(m.group(2))}", styles["body"]))
            i += 1
            continue

        story.append(Paragraph(clean(raw.strip()), styles["body"]))
        i += 1

    return story


def add_page_number(canvas, doc):
    canvas.saveState()
    canvas.setFont(FONT, 8)
    canvas.setFillColor(colors.grey)
    canvas.drawCentredString(A4[0] / 2, 10 * mm, f"MathAnimals PRD v2.0 FINAL  |  Page {canvas.getPageNumber()}")
    canvas.restoreState()


def main() -> int:
    if not MD_PATH.exists():
        print(f"Missing markdown: {MD_PATH}", file=sys.stderr)
        return 1
    if not FONT_PATH.exists():
        print(f"Missing font: {FONT_PATH}", file=sys.stderr)
        return 1

    register_font()
    styles = build_styles()
    md_text = MD_PATH.read_text(encoding="utf-8")
    story = md_to_story(md_text, styles)

    doc = SimpleDocTemplate(
        str(PDF_PATH),
        pagesize=A4,
        leftMargin=14 * mm,
        rightMargin=14 * mm,
        topMargin=14 * mm,
        bottomMargin=16 * mm,
        title="MathAnimals PRD v2.0 FINAL",
        author="MathAnimals Product Team",
    )
    doc.build(story, onFirstPage=add_page_number, onLaterPages=add_page_number)
    print(f"Wrote {PDF_PATH} ({PDF_PATH.stat().st_size // 1024} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
