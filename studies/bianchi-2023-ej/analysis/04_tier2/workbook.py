"""Read the deposited Stata export (SpreadsheetML) for the pupils row."""
import json
import xml.etree.ElementTree as ET
from pathlib import Path

path = Path("data/raw/upstream/3 Replication package/results/table_5.xls")
sheet = ET.parse(path)
rows = [[cell.findtext("{*}Data") for cell in row.findall("{*}Cell")]
        for row in sheet.findall(".//{*}Row")]
header = next(row for row in rows if row and row[0] == "VARIABLES")
treatment_row = next(i for i, row in enumerate(rows) if row and row[0] == "layer1_match_post")
columns = [i for i, name in enumerate(header) if name == "iscritti_nido_2"]
assert len(columns) == 2
geographies = next(row for row in rows if "region-year" in row and "Province-year" in row)
paper = json.loads(Path("results/concordance.json").read_text())["values"]
data = {}
for col, short, geography in zip(columns, ["ry", "py"], ["region-year", "province-year"]):
    assert geographies[col].lower() == geography
    target = paper[f"t5_pupils_{short}_se"]
    data[short] = {
        "workbook_se": float(rows[treatment_row + 1][col].strip("()")),
        "paper_se": float(target["original"]["value"]),
        "translated_se": target["reproduced"]["value"],
    }
print(json.dumps(data))

