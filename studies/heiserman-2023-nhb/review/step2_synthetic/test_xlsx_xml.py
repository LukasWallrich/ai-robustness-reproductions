#!/usr/bin/env python3
"""Create a minimal valid .xlsx workbook with a named sheet 'tokens and ln_numbersearches'
and formulas + cached values, to verify base R unzip/readLines + readxl::read_excel."""
import zipfile
from pathlib import Path

out = Path("review/step2_synthetic/synthetic_meta.xlsx")
out.parent.mkdir(parents=True, exist_ok=True)

content_types = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>"""

rels = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>"""

wb = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
          xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="tokens and ln_numbersearches" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>"""

wb_rels = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>"""

sheet1 = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetData>
    <row r="1">
      <c r="A1" t="inlineStr"><is><t>study</t></is></c>
      <c r="B1" t="inlineStr"><is><t>yi</t></is></c>
      <c r="C1" t="inlineStr"><is><t>ai</t></is></c>
      <c r="D1" t="inlineStr"><is><t>wy</t></is></c>
    </row>
    <row r="2">
      <c r="A2"><v>1</v></c>
      <c r="B2"><v>-0.25</v></c>
      <c r="C2"><v>60</v></c>
      <c r="D2"><f>B2*C2</f><v>-15</v></c>
    </row>
    <row r="3">
      <c r="A3"><v>2</v></c>
      <c r="B3"><v>-0.20</v></c>
      <c r="C3"><v>60</v></c>
      <c r="D3"><f>B3*C3</f><v>-12</v></c>
    </row>
    <row r="4">
      <c r="A4" t="inlineStr"><is><t>pooled</t></is></c>
      <c r="B4"><f>SUM(D2:D3)/SUM(C2:C3)</f><v>-0.225</v></c>
    </row>
  </sheetData>
</worksheet>"""

with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED) as zf:
    zf.writestr("[Content_Types].xml", content_types)
    zf.writestr("_rels/.rels", rels)
    zf.writestr("xl/workbook.xml", wb)
    zf.writestr("xl/_rels/workbook.xml.rels", wb_rels)
    zf.writestr("xl/worksheets/sheet1.xml", sheet1)

print("Wrote", out)
