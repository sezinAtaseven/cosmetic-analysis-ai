"""Generate pinned catalog migrations from European Publications Office XHTML."""
import argparse
import re
import unicodedata
import xml.etree.ElementTree as ET
from pathlib import Path

FUNCTIONS = {
    "moisturising": "MOISTURIZING", "humectant": "HUMECTANT",
    "antioxidant": "ANTIOXIDANT", "emollient": "EMOLLIENT", "soothing": "SOOTHING",
    "solvent": "SOLVENT", "emulsifying": "EMULSIFIER", "viscosity controlling": "THICKENER",
    "preservative": "PRESERVATIVE", "buffering": "PH_ADJUSTER", "cosmetic colorant": "COLORANT",
    "surfactant": "SURFACTANT", "skin conditioning": "SKIN_CONDITIONING",
    "hair conditioning": "HAIR_CONDITIONING", "cleansing": "CLEANSING",
}
LEGAL = "https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en"
HAZARDS = {
    "H350": "CARCINOGENICITY", "H350i": "CARCINOGENICITY", "H351": "CARCINOGENICITY",
    "H315": "IRRITATION", "H319": "IRRITATION", "H317": "POTENTIAL_ALLERGEN",
    "H314": "TOXICOLOGY_CONCERN", "H370": "TOXICOLOGY_CONCERN",
    "H371": "TOXICOLOGY_CONCERN", "H372": "TOXICOLOGY_CONCERN", "H373": "TOXICOLOGY_CONCERN",
}


def key(name):
    name = unicodedata.normalize("NFKC", name).lower().translate(str.maketrans("’‐‑–−", "'----"))
    return re.sub(r" *([,()/\[\]{}-]) *", r"\1", " ".join(name.split()))


def rows(path):
    return [
        [" ".join("".join(cell.itertext()).split()) for cell in row
         if cell.tag.endswith(("}td", "}th"))]
        for row in ET.parse(path).getroot().iter() if row.tag.endswith("}tr")
    ]


def ids(value, pattern):
    return sorted(set(re.findall(pattern, value)))

def clp(data):
    inventory = [row for row in data if len(row) == 11
                 and re.fullmatch(r"\d{3}-\d{3}-\d{2}-\d", row[0])]
    if len(inventory) != 3998:
        raise ValueError("Unexpected consolidated CLP table size")
    return [
        [q(value) for value in (row[0], row[3], row[2], hazard, HAZARDS[hazard], row[9], row[10])]
        for row in inventory
        if re.fullmatch(r"\d{2,7}-\d{2}-\d", row[3]) and re.fullmatch(r"\d{3}-\d{3}-\d", row[2])
        for hazard in sorted(set(re.findall(r"\bH\d{3}[a-z]?\b", row[5])) & HAZARDS.keys())
    ]


def q(value):
    return "'" + value.replace("'", "''") + "'"


def array(values):
    return "ARRAY[" + ",".join(q(value) for value in values) + "]::text[]"


def insert(table, columns, records):
    if records:
        return f"INSERT INTO {table} ({columns}) VALUES\n" + ",\n".join(
            "    (" + ", ".join(record) + ")" for record in records
        ) + ";\n"
    return ""


def source(code, title, url, release):
    return insert("catalog_sources", "code, title, source_url, release, reuse_url",
                  [[q(value) for value in (code, title, url, release, LEGAL)]])


def historical(data):
    inventory = [r for r in data if len(r) == 8][1:]
    if len(inventory) != 7660:
        raise ValueError("Unexpected official 2006 inventory size")
    codes = dict(FUNCTIONS)
    records, tags = [], []
    for index, row in enumerate(inventory, 1):
        name = key(row[0])
        if not name:
            continue
        cas = ids(row[3], r"(?<!\d)\d{2,7}-\d{2}-\d(?!\d)")
        ec = ids(row[4], r"(?<!\d)\d{3}-\d{3}-\d(?!\d)")
        records.append([str(index), q(name), array(cas), array(ec)])
        for function in sorted(set(re.split(r"[/;,]", row[7].lower().strip("� ")))):
            function = function.strip()
            if not re.fullmatch(r"[a-z]+(?: [a-z]+)*", function) or function in {
                "viscosity", "controlling", "sufactant", "foaming cleansing", "hair waving"
            }:
                continue
            code = codes.setdefault(function, "FUNCTION_" + function.upper().replace(" ", "_"))
            tags.append([str(index), q(code), q(function)])
    return records, tags, sorted(set(codes.values()) - set(FUNCTIONS.values()))


def allergens(data):
    records = []
    if len([r for r in data if len(r) == 9]) != 64:
        raise ValueError("Unexpected 2023 Annex III table size")
    for row in data:
        if len(row) != 9 or not re.fullmatch(r"\D*\d+\D*", row[0]) or not row[2]:
            continue
        # Only entries with the characteristic declaration thresholds support this tag.
        if not all(x in row[7] for x in ("0,001", "0,01", "leave-on", "rinse-off")):
            continue
        number = re.search(r"\d+", row[0]).group()
        cas = ids(row[3], r"(?<!\d)\d{2,7}-\d{2}-\d(?!\d)")
        ec = ids(row[4], r"(?<!\d)\d{3}-\d{3}-\d(?!\d)")
        names = sorted({key(name) for name in row[2].split(";") if name.strip()})
        records.append([number, array(names), array(cas), array(ec)])
    if len(records) < 50:
        raise ValueError("Unexpected number of fragrance label entries")
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", choices=("functions", "allergens", "clp"))
    parser.add_argument("xhtml", type=Path)
    parser.add_argument("template", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    data = rows(args.xhtml)
    if args.source == "functions":
        identities, tags, extra = historical(data)
        values = source("EU-2006-257", "EU inventory of cosmetic ingredient functions (2006)",
                        "https://eur-lex.europa.eu/eli/dec/2006/257/oj/eng", "2006/257/EC")
        values += insert("ingredient_tags", "code, category",
                         [[q(code), q("FUNCTION")] for code in extra + [
                             "SURFACTANT", "SKIN_CONDITIONING", "HAIR_CONDITIONING", "CLEANSING"
                         ]])
        values += insert("eu_function_identity", "position, normalized_name, cas, ec", identities)
        values += insert("eu_function_stage", "position, code, label", tags)
    elif args.source == "allergens":
        values = source("EU-2023-1545", "EU fragrance allergen labelling amendment",
                        "https://eur-lex.europa.eu/eli/reg/2023/1545/oj/eng", "2023/1545")
        values += insert("eu_allergen_stage", "position, names, cas, ec", allergens(data))
    else:
        values = source("EU-CLP-20250901", "EU CLP harmonised substance classifications",
                        "https://eur-lex.europa.eu/eli/reg/2008/1272/2025-09-01/eng", "2025-09-01")
        values += insert("eu_clp_stage", "ref, cas, ec, hazard, tag, limits, notes", clp(data))
    output = args.template.read_text(encoding="utf-8").replace("-- GENERATED VALUES", values)
    args.output.write_text(output, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
