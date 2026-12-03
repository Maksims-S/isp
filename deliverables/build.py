"""Build the report (DOCX + PDF) and the presentation (PPTX).

Requires: pip install python-docx python-pptx ; LibreOffice (soffice) for PDF.
Run: python deliverables/build.py
Sources: deliverables/report.md, docs/theory.md, deliverables/results-08-10.json
"""

import json
from pathlib import Path
import re
import shutil
import subprocess

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor
from pptx import Presentation
from pptx.dml.color import RGBColor as PRGB
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Emu, Pt as PPt

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT_DOCX = HERE / "ISP-atskaite.docx"
OUT_PPTX = HERE / "ISP-prezentacija.pptx"
TITLE = "Mākslīgā intelekta pielietojums IT sistēmu pārvaldībā"
SUBTITLE = "Grupu darbs kursā ISP · Tēma Nr. 2"
DATE = "2026. gada decembris"
ACCENT = RGBColor(0x1F, 0x4E, 0x79)

results = json.loads((HERE / "results-08-10.json").read_text(encoding="utf-8"))


# ---------------------------------------------------------------- text
def load_report_markdown():
    theory = (ROOT / "docs" / "theory.md").read_text(encoding="utf-8")
    theory = theory.split("\n## Avoti")[0]
    theory = re.sub(r"^Tēma Nr\. 2:.*\n", "", theory, flags=re.M)
    report = (HERE / "report.md").read_text(encoding="utf-8").replace("@@THEORY@@", theory.strip())
    for key, value in results.items():
        report = report.replace(f"@@{key}@@", value)
    return report


INLINE = re.compile(r"(\*\*[^*]+\*\*|`[^`]+`|\[[^\]]+\]\([^)]+\))")


def add_inline(paragraph, text, size=None):
    for part in INLINE.split(text):
        if not part:
            continue
        if part.startswith("**"):
            run = paragraph.add_run(part[2:-2]); run.bold = True
        elif part.startswith("`"):
            run = paragraph.add_run(part[1:-1]); run.font.name = "Consolas"
            run._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
        elif part.startswith("["):
            run = paragraph.add_run(re.match(r"\[([^\]]+)\]", part).group(1))
        else:
            run = paragraph.add_run(part)
        if size:
            run.font.size = Pt(size)


def add_page_number(section):
    paragraph = section.footer.paragraphs[0]
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = paragraph.add_run()
    for tag, text in (("begin", None), (None, "PAGE"), ("end", None)):
        if tag:
            element = OxmlElement("w:fldChar"); element.set(qn("w:fldCharType"), tag)
        else:
            element = OxmlElement("w:instrText"); element.set(qn("xml:space"), "preserve"); element.text = text
        run._r.append(element)


def build_docx(markdown):
    doc = Document()
    section = doc.sections[0]
    section.page_height, section.page_width = Cm(29.7), Cm(21.0)
    for side in ("left_margin", "right_margin"):
        setattr(section, side, Cm(2.5))
    section.top_margin = section.bottom_margin = Cm(2.0)
    styles = doc.styles
    styles["Normal"].font.name = "Calibri"; styles["Normal"].font.size = Pt(11)
    styles["Normal"].paragraph_format.space_after = Pt(6)
    for name, size in (("Heading 1", 16), ("Heading 2", 13), ("Heading 3", 12)):
        styles[name].font.name = "Calibri"; styles[name].font.size = Pt(size)
        styles[name].font.color.rgb = ACCENT

    # title page
    for _ in range(8):
        doc.add_paragraph()
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run(TITLE); r.bold = True; r.font.size = Pt(24); r.font.color.rgb = ACCENT
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run(SUBTITLE); r.font.size = Pt(14)
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = p.add_run("Atskaite"); r.font.size = Pt(14)
    for _ in range(10):
        doc.add_paragraph()
    if results.get("authors"):
        p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.add_run(results["authors"]).font.size = Pt(12)
    p = doc.add_paragraph(); p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run(DATE).font.size = Pt(12)
    body = doc.add_section(WD_SECTION.NEW_PAGE)
    body.footer.is_linked_to_previous = False
    add_page_number(body)

    chapter = 0
    lines = markdown.splitlines()
    i = 0
    first_chapter = True
    while i < len(lines):
        line = lines[i]
        if line.startswith("```"):
            i += 1
            while i < len(lines) and not lines[i].startswith("```"):
                i += 1
            i += 1
            continue
        if line.startswith("# "):
            chapter += 1
            if not first_chapter:
                doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
            first_chapter = False
            doc.add_heading(f"{chapter}. {line[2:].strip()}", level=1)
        elif line.startswith("## "):
            doc.add_heading(line[3:].strip(), level=2)
        elif line.startswith("### "):
            doc.add_heading(line[4:].strip(), level=3)
        elif line.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if not all(re.fullmatch(r":?-+:?", c) for c in cells):
                    rows.append(cells)
                i += 1
            table = doc.add_table(rows=len(rows), cols=len(rows[0]))
            table.style = "Light Grid Accent 1"
            for r_index, row in enumerate(rows):
                for c_index, value in enumerate(row):
                    cell = table.cell(r_index, c_index)
                    cell.paragraphs[0].paragraph_format.space_after = Pt(0)
                    add_inline(cell.paragraphs[0], value, size=9)
            doc.add_paragraph()
            continue
        elif re.match(r"^\s*- ", line):
            add_inline(doc.add_paragraph(style="List Bullet"), re.sub(r"^\s*- ", "", line))
        elif re.match(r"^\d+\. ", line):
            number, text = line.split(". ", 1)
            para = doc.add_paragraph()
            para.paragraph_format.left_indent = Cm(0.75)
            para.paragraph_format.first_line_indent = Cm(-0.6)
            para.paragraph_format.space_after = Pt(3)
            para.add_run(f"{number}.\t")
            para.paragraph_format.tab_stops.add_tab_stop(Cm(0.75))
            add_inline(para, text)
        elif line.strip():
            add_inline(doc.add_paragraph(), line.strip())
        i += 1
    doc.save(OUT_DOCX)


# ---------------------------------------------------------------- slides
DARK = PRGB(0x13, 0x2A, 0x43)
BLUE = PRGB(0x1F, 0x6F, 0xB2)
LIGHT = PRGB(0xF3, 0xF6, 0xFA)
GREY = PRGB(0x44, 0x4F, 0x5A)
GREEN = PRGB(0x2E, 0x7D, 0x32)
ORANGE = PRGB(0xC6, 0x6A, 0x00)


def slide_base(prs, title, section):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    bar = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, Emu(914400 * 0.95))
    bar.fill.solid(); bar.fill.fore_color.rgb = DARK; bar.line.fill.background()
    tf = bar.text_frame; tf.margin_left = Emu(457200)
    p = tf.paragraphs[0]; p.text = title; p.font.size = PPt(28); p.font.bold = True
    p.font.color.rgb = PRGB(0xFF, 0xFF, 0xFF); p.alignment = PP_ALIGN.LEFT
    tag = s.shapes.add_textbox(prs.slide_width - Emu(914400 * 3.2), Emu(914400 * 7.0), Emu(914400 * 3.0), Emu(300000))
    tp = tag.text_frame.paragraphs[0]; tp.text = section; tp.font.size = PPt(11)
    tp.font.color.rgb = GREY; tp.alignment = PP_ALIGN.RIGHT
    return s


def bullets(slide, items, left, top, width, height, size=22):
    box = slide.shapes.add_textbox(Emu(914400 * left), Emu(914400 * top), Emu(914400 * width), Emu(914400 * height))
    tf = box.text_frame; tf.word_wrap = True
    for n, item in enumerate(items):
        p = tf.paragraphs[0] if n == 0 else tf.add_paragraph()
        level = 1 if item.startswith("  ") else 0
        text = item.strip()
        bold = None
        if text.startswith("**") and "**" in text[2:]:
            bold, text = text[2:].split("**", 1)
        p.level = level
        prefix = "– " if level else "• "
        r = p.add_run(); r.text = prefix + (bold or ""); r.font.bold = bool(bold)
        r.font.size = PPt(size - 3 * level); r.font.color.rgb = DARK if bold else GREY
        if text:
            r2 = p.add_run(); r2.text = text; r2.font.size = PPt(size - 3 * level); r2.font.color.rgb = GREY
        p.space_after = PPt(12)
    return box


def card(slide, left, top, width, height, head, body, color=BLUE, size=17):
    shape = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Emu(914400 * left), Emu(914400 * top), Emu(914400 * width), Emu(914400 * height))
    shape.fill.solid(); shape.fill.fore_color.rgb = LIGHT; shape.line.color.rgb = color
    shape.adjustments[0] = 0.06
    tf = shape.text_frame; tf.word_wrap = True; tf.vertical_anchor = MSO_ANCHOR.TOP
    tf.margin_left = tf.margin_right = Emu(160000); tf.margin_top = Emu(140000)
    p = tf.paragraphs[0]; p.text = head; p.font.bold = True; p.font.size = PPt(size + 3); p.font.color.rgb = color
    p.alignment = PP_ALIGN.LEFT; p.space_after = PPt(10)
    for line in body:
        q = tf.add_paragraph(); q.text = line; q.font.size = PPt(size); q.font.color.rgb = GREY
        q.alignment = PP_ALIGN.LEFT; q.space_after = PPt(6)
    return shape


def notes(slide, text):
    slide.notes_slide.notes_text_frame.text = text


def build_pptx():
    prs = Presentation()
    prs.slide_width, prs.slide_height = Emu(12192000), Emu(6858000)

    # 1 title
    s = prs.slides.add_slide(prs.slide_layouts[6])
    bg = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, prs.slide_height)
    bg.fill.solid(); bg.fill.fore_color.rgb = DARK; bg.line.fill.background()
    box = s.shapes.add_textbox(Emu(914400), Emu(914400 * 2.3), Emu(914400 * 11.3), Emu(914400 * 3))
    tf = box.text_frame; tf.word_wrap = True
    for n, (text, size, color) in enumerate([(TITLE, 40, PRGB(0xFF, 0xFF, 0xFF)), (SUBTITLE, 20, PRGB(0x9E, 0xC5, 0xEA)),
                                             ("Teorija · 10 praktiski eksperimenti ar ChatGPT tipa rīkiem", 18, PRGB(0xD0, 0xD8, 0xE0))] + ([(results["authors"], 16, PRGB(0xD0, 0xD8, 0xE0))] if results.get("authors") else [])):
        p = tf.paragraphs[0] if n == 0 else tf.add_paragraph()
        p.text = text; p.font.size = PPt(size); p.font.color.rgb = color; p.font.bold = n == 0
        p.space_after = PPt(14)
    notes(s, "Prezentācija: 3 minūtes teorija (4 slaidi), 7 minūtes praktika (5 slaidi), noslēgums.")

    # 2 Q1
    s = slide_base(prs, "Kādas AI sistēmas var izmantot?", "Teorija · 1")
    card(s, 0.5, 1.4, 4.0, 4.9, "Sarunu asistenti", ["ChatGPT (OpenAI)", "Gemini (agrāk Bard, Google)", "Claude (Anthropic)", "Grok (xAI), Microsoft Copilot", "Lokāli: Llama, Mistral, Qwen"])
    card(s, 4.67, 1.4, 4.0, 4.9, "Termināļa aģenti", ["GitHub Copilot", "OpenAI Codex CLI", "Claude Code", "Cursor", "Strādā ar failiem un komandrindu"])
    card(s, 8.83, 1.4, 4.0, 4.9, "Iebūvēts AI", ["Uzraudzībā un SIEM", "Servisa pārvaldībā (ITSM)", "Mākoņplatformās", "Tīkla iekārtu pārvaldībā", "(sīkāk — 4. slaidā)"])
    notes(s, "Trīs grupas. Bard 2024. gadā pārdēvēts par Gemini. Mūsu darbā: Claude (01–03), Codex CLI (04–06), Claude Code (07–10).")

    # 3 Q2 + Q3
    s = slide_base(prs, "Ikdienas lietojums, plusi un mīnusi", "Teorija · 2–3")
    bullets(s, ["**Plānošana un izvēle: **arhitektūra, salīdzinājumi", "**Ieviešana un konfigurēšana: **skripti, konfigurācijas",
                "**Uzturēšana: **uzraudzība, žurnāli, rezerves kopijas", "**Kļūdu labošana: **kļūdu skaidrošana, diagnostika",
                "**Dokumentācija: **instrukcijas, incidentu kopsavilkumi"], 0.5, 1.3, 6.4, 5)
    card(s, 7.1, 1.3, 2.75, 5.0, "Plusi", ["Ātrums", "Plašas zināšanas", "Strukturēšana", "Drošības atgādinājumi", "Pieejamība"], color=GREEN)
    card(s, 10.05, 1.3, 2.85, 5.0, "Mīnusi", ["Pārliecinātas kļūdas", "Nezina mūsu vidi", "Versiju atšķirības", "Nedeterminētība", "Atbildība — cilvēkam"], color=ORANGE)
    notes(s, "Katram virzienam — mūsu eksperiments. Mīnusi redzami praksē: 03 ($args kļūda), 04 un 06 (nepareizi ceļi), 07 (nepamatota hipotēze).")

    # 4 Q4 + Q5 + Q6
    s = slide_base(prs, "Drošības riski, analizējamie dati, integrācija", "Teorija · 4–6")
    card(s, 0.5, 1.3, 4.0, 5.1, "Drošības riski", ["Konfidenciālu datu noplūde", "Bīstamas komandas", "Nedrošs kods (zip slip, injekcijas)", "Uzvedņu injekcija aģentiem", "Pārmērīgas tiesības", "Pārmērīga uzticēšanās"], color=ORANGE)
    card(s, 4.67, 1.3, 4.0, 5.1, "Ko var analizēt", ["Žurnāli (web, Event Log, syslog)", "Konfigurācijas (JSON, YAML)", "Kļūdas un komandu izvade", "Metrikas un pieejamība", "Skripti, drošības notikumi", "Pieteikumi un dokumentācija"])
    card(s, 8.83, 1.3, 4.0, 5.1, "Jau integrēts AI", ["Microsoft Copilot for Security", "ServiceNow Now Assist", "Datadog, Dynatrace, Splunk", "AWS Amazon Q, Google Gemini Cloud Assist", "Red Hat Ansible Lightspeed", "Cisco, Juniper Mist AI"], color=GREEN)
    notes(s, "Riski: OWASP Top 10 for LLM, NIST AI RMF. Pretpasākumi: anonimizēt, izolēta vide, -WhatIf, minimālas tiesības.")

    # 5 method
    s = slide_base(prs, "Praktiskā daļa: stends un metodika", "Praktika")
    bullets(s, ["**LAN Party stends: **statiska vietne + Python serveris", "  tikai 127.0.0.1, JSONL žurnāls, PowerShell start/check",
                "**Viens stends visiem 10 eksperimentiem**", "**Katram eksperimentam:**", "  precīza uzvedne → nelabota AI atbilde",
                "  pārbaude izolētā vidē → labojumi", "  pierādījumi: izvade, CSV, ekrānuzņēmumi"], 0.5, 1.3, 7.4, 5)
    card(s, 8.1, 1.4, 4.7, 4.6, "AI rīki", ["Claude (Sonnet 5.5) — 01–03", "OpenAI Codex CLI — 04–06", "Claude Code (Opus 5.5) — 07–10", "", "Visi materiāli: GitHub repozitorijs, mape experiments/"])
    notes(s, "Galvenais princips: AI rezultāts netiek pieņemts bez neatkarīgas pārbaudes.")

    # 6 table
    s = slide_base(prs, "10 eksperimenti — kopsavilkums", "Praktika")
    rows = [("Nr.", "Virziens", "Uzdevums", "Pirmā atbilde", "Rezultāts"),
            ("01", "Plānošana", "Arhitektūras plāns", "Daļēji", "Pieņemts ar precizējumiem"),
            ("02", "Izvēle", "Python / VM / Docker", "Daļēji", "Python izvēle pieņemta"),
            ("03", "Ieviešana", "Palaišanas skripts", "Nē", "Pieņemts pēc labojuma"),
            ("04", "Konfigurēšana", "Otra instance, cits ports", "Daļēji", "Pieņemts pēc ceļu labojuma"),
            ("05", "Kļūdu labošana", "Aizņemts ports", "Jā", "Apstiprināts"),
            ("06", "Uzturēšana", "Pieejamības uzraudzība", "Jā", "Pieņemts"),
            ("07", "Uzturēšana", "Žurnāla analīze", "Daļēji", "Hipotēze labota"),
            ("08", "Uzturēšana", "Rezerves kopija", results["R08"], results["S08"]),
            ("09", "Kļūdu labošana", "Atjaunošana", results["R09"], results["S09"]),
            ("10", "Uzturēšana", "Žurnālu tīrīšana", results["R10"], results["S10"])]
    table = s.shapes.add_table(len(rows), 5, Emu(914400 * 0.5), Emu(914400 * 1.2), Emu(914400 * 12.3), Emu(914400 * 5.4)).table
    for c, w in enumerate((0.7, 2.2, 3.4, 2.4, 3.6)):
        table.columns[c].width = Emu(int(914400 * w))
    for r, row in enumerate(rows):
        for c, value in enumerate(row):
            cell = table.cell(r, c); cell.text = value
            p = cell.text_frame.paragraphs[0]; p.font.size = PPt(13); p.font.bold = r == 0
            if r and c == 3:
                p.font.color.rgb = GREEN if value == "Jā" else (ORANGE if value in ("Nē", "Daļēji") else GREY)
    notes(s, "Tikai 4 no 10 (05, 06, 09, 10) AI pirmā atbilde darbojās bez labojumiem. Tieši tas ir galvenais praktiskais secinājums.")

    # 7 errors 03/04/06
    s = slide_base(prs, "Ko atklāja pārbaude: ieviešana un konfigurēšana", "Praktika · 03, 04, 06")
    card(s, 0.5, 1.3, 4.0, 5.0, "03 · $args konflikts", ["AI skripts noraidīja strādājošu Python (kods 10).", "Parametrs $Args sakrita ar PowerShell automātisko $args.", "Pēc pārsaukšanas: 11/11 scenāriji OK."], color=ORANGE)
    card(s, 4.67, 1.3, 4.0, 5.0, "04 · nepareizi ceļi", ["Komandas ar .\\lab\\ prefiksu → CommandNotFoundException.", "AI nezināja repozitorija struktūru.", "SHA-256: 24 oriģinālie faili nemainīti."], color=ORANGE)
    card(s, 8.83, 1.3, 4.0, 5.0, "05–06 · strādāja", ["05: porta konflikta diagnoze precīza, PID apstiprināts.", "06: 4 scenāriji — PASS, apturēšana, nepareizs marķieris, taimauts.", "HTTP 200 ≠ pareizs saturs."], color=GREEN)
    notes(s, "Kļūdas nav redzamas, lasot kodu — tās atklāja tikai palaišana.")

    # 8 log analysis
    s = slide_base(prs, "07 · Žurnāla analīze: skaitļi pareizi, cēlonis nē", "Praktika · 07")
    bullets(s, ["**AI: **8 pieprasījumi — 4×200, 4×404, katram norādītas rindas", "**AI: **3×404 vienam attēlam missing-cover.jpg",
                "**AI: **„uzbrukums no 404 nav secināms\" — korekti", "**AI hipotēze: **„visticamāk, salauzta atsauce vietnē\"",
                "**Pārbaude (verify.py): **10/10 skaitļu sakritības", "**Bet: **vietnes failos atsauces NAV → hipotēze atspēkota",
                "**Labots: **404 rada ārējs pieprasījums, vietne nav jālabo"], 0.5, 1.3, 12.2, 5.2)
    notes(s, "AI kā pirmais filtrs — labi. Cēloņa secinājumi jāpārbauda sistēmā.")

    # 9 backup / restore / cleanup
    s = slide_base(prs, "08–10 · Rezerves kopija, atjaunošana, tīrīšana", "Praktika · 08–10")
    card(s, 0.5, 1.3, 4.0, 5.0, "08 · Kopija", ["ZipArchive, nevis Compress-Archive (5.1 ceļi ar \\)", "SHA-256 manifests", "CreateNew — nepārraksta", "Kļūda 5.1: komats metodes izsaukumā → labots", "Rezultāts: " + results["S08"]])
    card(s, 4.67, 1.3, 4.0, 5.0, "09 · Atjaunošana", ["Tikai jaunā mapē", "Aizsardzība pret zip slip", "Bojāts fails → MISMATCH", "Atjaunotā vietne uz brīva porta", "Rezultāts: " + results["S09"]])
    card(s, 8.83, 1.3, 4.0, 5.0, "10 · Tīrīšana", ["Tikai cleanup-demo, bez rekursijas", "-WhatIf, robeža, access.jsonl", "Junction un ..\\.. noraidīti", "-NowUtc atkārtojamam testam", "Rezultāts: " + results["S10"]])
    notes(s, "08: skripts Windows PowerShell 5.1 nepalaidās (sintakses kļūda), pēc vienas rindas labojuma 11/11. 09: 12/12, atjaunotā vietne darbojas, bojāts fails atpazīts. 10: 13/13, -WhatIf, robeža, junction. Pārbaude: experiments/run-windows-checks.cmd.")

    # 10 conclusions
    s = slide_base(prs, "Secinājumi", "Noslēgums")
    bullets(s, ["**AI paātrina **plānošanu, skriptus, diagnostiku un analīzi", "**Pirmā atbilde bieži nav galīgā: **platformas specifika, ceļi, hipotēzes",
                "**Neatkarīga pārbaude ir obligāta: **palaišana, SHA-256, skaitīšana", "**Skaidra uzvedne = drošāks rezultāts: **-WhatIf, validācija",
                "**Riski: **dati, bīstamas komandas, aģentu tiesības", "**AI ir administratora palīgs, nevis aizvietotājs**"], 0.5, 1.3, 12.2, 5.2, size=24)
    notes(s, "Paldies! Jautājumi.")
    prs.save(OUT_PPTX)


def main():
    build_docx(load_report_markdown())
    build_pptx()
    soffice = shutil.which("soffice") or shutil.which("libreoffice")
    if soffice:
        subprocess.run([soffice, "--headless", "--convert-to", "pdf", "--outdir", str(HERE), str(OUT_DOCX)], check=True, capture_output=True)
        print(f"PDF:  {OUT_DOCX.with_suffix('.pdf')}")
    else:
        print("LibreOffice nav atrasts — PDF neizveidots (atver DOCX un saglabā kā PDF).")
    print(f"DOCX: {OUT_DOCX}\nPPTX: {OUT_PPTX}")


if __name__ == "__main__":
    main()
