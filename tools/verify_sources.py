#!/usr/bin/env python3
"""Compare original source files in a folder or ZIP against the committed manifest."""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile

MANIFEST = Path(__file__).resolve().parents[1] / "data" / "source-manifest.json"


def verify(read, rows):
    problems = []
    for row in rows:
        name = row["file"]
        try:
            data = read(name)
        except (FileNotFoundError, KeyError):
            problems.append(f"missing: {name}")
            continue
        if len(data) != row["bytes"] or hashlib.sha256(data).hexdigest() != row["sha256"]:
            problems.append(f"different edition or bytes: {name}")
    return problems


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="directory with manifest filenames, or a source ZIP")
    parser.add_argument("--extractors-only", action="store_true", help="only verify the six inputs for the text extractors")
    args = parser.parse_args()
    rows = json.loads(MANIFEST.read_text())
    if args.extractors_only:
        rows = [row for row in rows if row["purpose"] == "extractor"]
    if args.source.is_dir():
        problems = verify(lambda n: (args.source / n).read_bytes(), rows)
    elif zipfile.is_zipfile(args.source):
        with zipfile.ZipFile(args.source) as archive:
            problems = verify(archive.read, rows)
    else:
        parser.error("give a source directory or a ZIP file")
    if problems:
        raise SystemExit("\n".join(problems))
    print(f"Verified {len(rows)} source files against the repository manifest.")


if __name__ == "__main__":
    main()
