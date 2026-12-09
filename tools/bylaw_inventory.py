#!/usr/bin/env python3
"""Inventory numbered headings in a text PDF; audit a reviewed, pinned edition.

  python3 tools/bylaw_inventory.py new.pdf --candidate  # JSON on stdout, unreviewed
  python3 tools/bylaw_inventory.py 13-023.pdf           # verify checked-in outputs
  python3 tools/bylaw_inventory.py 13-023.pdf --write   # regenerate outputs
Requires Python 3.9+ and PyMuPDF 1.26.5.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path
from articles import HEADER, NUM, WORD, lean_list, quoted, table

ROOT = Path(__file__).resolve().parents[1]
SHA = "18935d62a2bd940856dd8182825b2ee5cc59dfda8278d27c9f29b66e337d06ae"
# Manual identifications of the nine printed items in art. 30. The inventory
# checks their presence independently against a short identifier in each item.
REPEALS = [("C-1.1","Montréal","provisions"),("1031","Anjou","provisions"),
           ("416","Île-Bizard","whole"),("2059","LaSalle","provisions"),
           ("835","Pierrefonds","whole"),("175","Roxboro","provisions"),
           ("944","Saint-Laurent","provisions"),("2084","Saint-Léonard","whole"),
           ("1120","Verdun","provisions")]

# The reviewed list names the target after « règlement no » or « chapitre ».
# Read the entire identifier so a number embedded in a different instrument or
# preceded by « article » cannot accidentally validate a manual identification.
INSTRUMENT = re.compile(
    r"\b(?:règlement\s+n[oº°]|chapitre)\s+([A-Z0-9]+(?:[-.][A-Z0-9]+)*)\b", re.I
)


def printed_instrument(text):
    m = INSTRUMENT.search(text)
    return m[1] if m else None


def printed_repeal_scope(text):
    """Read the direct object of « abroge » in each enumerated item."""
    if re.match(r"les articles\b", text, re.I):
        return "provisions"
    if re.match(r"le règlement\b", text, re.I):
        return "whole"
    raise ValueError(f"Unrecognized repeal wording: {text!r}")


def scan(pdf_bytes):
    import pymupdf
    heads, bodies = [], []
    active = False
    with pymupdf.open(stream=pdf_bytes, filetype="pdf") as doc:
        for p, page in enumerate(doc, 1):
            for raw in page.get_text(sort=True).splitlines():
                line = " ".join(raw.split())
                if not line or "Dernière mise à jour" in line:
                    continue
                m = HEADER.fullmatch(line)
                if m:
                    number, line = m.groups()
                    heads.append((number,p,line == "[Abrogé]."))
                    bodies.append([])
                    active = True
                elif line.startswith("_____"):
                    active = False
                if active:
                    bodies[-1].append((p,line))
        pages = len(doc)
    return pages,heads,bodies

def lean_file(heads,edges,named):
    h = lean_list([quoted(i) for i,_,_ in heads])
    retired = lean_list([quoted(i) for i,_,r in heads if r])
    e = lean_list(["("+quoted(a)+", "+quoted(b)+")" for a,_,b in edges])
    rn = lean_list(["("+quoted(i)+", "+("true" if k=="whole" else "false")+")" for i,_,k in named])
    return f"""import Std

/-! Generated from the pinned 13-023 consolidation. See notes/bylaw-inventory.md. -/
namespace MontrealLaw.BylawInventory

def waterArticles : List String := {h}
def waterRepealedHeadings : List String := {retired}
def waterReferences : List (String × String) := {e}
/-- Article 30's enumerated instruments. The flag is true for whole-instrument repeals. -/
def waterRepeals : List (String × Bool) := {rn}

theorem water_heading_count : waterArticles.length = 32 := by decide
theorem water_unique_headings : waterArticles.Nodup := by decide
theorem water_reference_count : waterReferences.length = 8 := by decide
theorem water_missing_targets :
    waterReferences.filter (fun e => !waterArticles.contains e.2) = [] := by decide
/-- None of the 32 printed headings carries a repeal marker in this edition. -/
theorem water_no_repealed_headings : waterRepealedHeadings = [] := by decide
/-- This follows directly from the empty repeal-marker inventory above. -/
theorem water_repealed_targets :
    waterReferences.filter (fun e => waterRepealedHeadings.contains e.2) = [] := by
  simp [water_no_repealed_headings]
theorem nine_named_instruments : waterRepeals.length = 9 := by decide
theorem three_whole_repeals : (waterRepeals.filter (fun p => p.2)).map Prod.fst =
    ["416","835","2084"] := by decide

end MontrealLaw.BylawInventory
"""

def findings(digest, pages, heads, edges, external, identified):
    ids = {n for n, _, _ in heads}
    retired = {n for n, _, repealed in heads if repealed}
    return {"bylaw":"13-023","edition":"2017-10-03","sha256":digest,"pdf_pages":pages,
            "article_headings":len(heads),"marked_repealed":sum(r for _,_,r in heads),
            "internal_article_destinations":len(edges),"explicit_external_article_groups":len(external),
            "missing_targets":[e for e in edges if e[2] not in ids],
            "references_to_repealed":[e for e in edges if e[2] in retired],
            "named_article_30_instruments":len(identified)}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pdf",type=Path)
    g=ap.add_mutually_exclusive_group()
    g.add_argument("--candidate",action="store_true")
    g.add_argument("--write",action="store_true")
    args = ap.parse_args()
    import pymupdf
    data = args.pdf.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if not args.candidate and (digest!=SHA or pymupdf.__version__!="1.26.5"):
        raise SystemExit("Audit requires the pinned 13-023 PDF and PyMuPDF 1.26.5.")
    pages,heads,bodies = scan(data)
    if args.candidate:
        print(json.dumps({"reviewed":False,"sha256":digest,"pages":pages,
                          "candidate_headings":[{"number":n,"page":p} for n,p,_ in heads]},indent=2))
        return
    edges,external=[] ,[]
    identified=[]
    for (src,_,_),lines in zip(heads,bodies):
        # The reference text never splits an article number between two PDF
        # pages in this pinned edition. Group locally for accurate pagination.
        for page in dict.fromkeys(p for p,_ in lines):
            body = " ".join(s for p,s in lines if p==page)
            hits = [m.start() for m in NUM.finditer(body)]
            for m in NUM.finditer(body):
                literal=m[1]
                if src=="30" or (src, literal)==("28","2651"):
                    external.append((src,page,literal))
                else:
                    if not re.fullmatch(r"\d+(?:\.\d+)*(?: et \d+)?", literal):
                        raise ValueError(f"Unknown internal citation in art. {src}: {literal!r}")
                    edges.extend((src,page,x) for x in literal.split(" et "))
            for m in re.finditer(r"cet (article)\b",body):
                hits.append(m.start(1))
                edges.append((src,page,src))
            if sorted(hits) != [m.start() for m in WORD.finditer(body)]:
                raise ValueError(f"Unclassified article mention in art. {src} on p. {page}")
        if src=="30":
            # Work from paragraph starts, not citations to numbered items mid-line.
            items=[]
            for _,s in lines:
                m=re.match(r"^([1-9])°\s+(.*)",s)
                if m:
                    items.append([int(m[1]),m[2]])
                elif items:
                    items[-1][1]+=" "+s
            if len(items) != len(REPEALS):
                raise ValueError("Unexpected number of named repeals in art. 30")
            for idx, (item, expected) in enumerate(zip(items, REPEALS), 1):
                no, text = item
                expected_code, place, expected_scope = expected
                code, scope = printed_instrument(text), printed_repeal_scope(text)
                if (no, code, scope) != (idx, expected_code, expected_scope):
                    raise ValueError(f"Review art. 30 item {no}: {code!r}, {scope!r}")
                identified.append((code,place,scope))
    if len(identified) != len(REPEALS):
        raise ValueError("Missing art. 30 repeal inventory")
    result = findings(digest, pages, heads, edges, external, identified)
    outputs={"results/bylaw-inventory-water.json":json.dumps(result,indent=2)+"\n",
        "results/bylaw-inventory-water-articles.csv":table(("article","page","status"),[(n,p,"repealed" if r else "text") for n,p,r in heads]),
        "results/bylaw-inventory-water-references.csv":table(("source","page","target"),edges),
        "results/bylaw-inventory-water-external.csv":table(("source","page","external_citation_as_printed"),external),
        "results/bylaw-inventory-water-repeals.csv":table(("article_30_item","instrument","territory","scope"),[(i,*r) for i,r in enumerate(identified,1)]),
        "MontrealLaw/BylawInventory.lean":lean_file(heads,edges,identified)}
    for name,content in outputs.items():
        path=ROOT/name
        if args.write: path.write_bytes(content.encode("utf-8"))
        elif path.read_bytes()!=content.encode("utf-8"): raise SystemExit("Mismatch: "+name)
    print(json.dumps(result))
if __name__=="__main__":
    main()
