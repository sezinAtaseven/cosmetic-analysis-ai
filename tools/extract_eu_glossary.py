"""Extract the numbered English annex from the official Cellar XHTML."""
import argparse
from pathlib import Path
import xml.etree.ElementTree as xml


def extract(source):
    root = xml.parse(source).getroot()
    entries = []
    for row in root.iter("{http://www.w3.org/1999/xhtml}tr"):
        cells = [" ".join("".join(cell.itertext()).split()) for cell in row
                 if cell.tag == "{http://www.w3.org/1999/xhtml}td"]
        if len(cells) == 2 and cells[0].isascii() and cells[0].isdigit():
            number, name = int(cells[0]), cells[1]
            if number != len(entries) + 1 or not name:
                raise ValueError(f"Unexpected annex entry {number}")
            entries.append(name)
    if len(entries) != 30418:
        raise ValueError(f"Expected 30,418 entries, found {len(entries)}")
    return entries


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    entries = extract(args.source)
    with args.output.open("w", encoding="utf-8", newline="\n") as output:
        for number, name in enumerate(entries, 1):
            output.write(f"{number}\t{name}\n")
