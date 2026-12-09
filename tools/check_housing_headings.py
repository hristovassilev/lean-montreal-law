#!/usr/bin/env python3
"""Compare the 03-096 CSV's headings and PDF pages with a pypdf extraction."""
import argparse
import csv
import hashlib
import io
from pathlib import Path
import re

PIN = "77534d18ceb6d4fa7cbc37b47872e475a72c88187b29948c6f88e7118cba30a2"
INVENTORY = Path(__file__).resolve().parents[1] / "data" / "articles.csv"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    args = parser.parse_args()
    data = args.pdf.read_bytes()
    if hashlib.sha256(data).hexdigest() != PIN:
        parser.exit(1, "Unexpected housing PDF. Use the September 1, 2026 edition.\n")
    from pypdf import PdfReader
    pages = PdfReader(io.BytesIO(data)).pages
    label = re.compile(r"^[ \t]*(\d+(?:\.\d+)*)\.(?=[ \t]|$)", re.MULTILINE)
    actual = [(match[1], number) for number, page in enumerate(pages, 1)
              for match in label.finditer(page.extract_text(extraction_mode="layout"))]
    with INVENTORY.open(encoding="utf-8", newline="") as src:
        want = [(r["article"], int(r["pdf_page"])) for r in csv.DictReader(src)]
    if actual != want:
        parser.exit(1, "The pypdf heading/page sequence differs from data/articles.csv.\n")
    print(f"Matched all {len(want)} article headings and their PDF pages in order.")


if __name__ == "__main__":
    main()
