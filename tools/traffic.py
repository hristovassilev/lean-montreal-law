#!/usr/bin/env python3
"""Verify two dated C-4.1 editions against their printed article/paragraph citations.

Usage: python3 tools/traffic.py BASE_PDF MHM_PDF [--write]
Requires Python 3.9+ and PyMuPDF 1.26.5. No network calls.
"""
import argparse
import bisect
import csv
import hashlib
import io
import json
import re
from pathlib import Path
from articles import article_range_targets

ROOT = Path(__file__).resolve().parents[1]
PINS = {
    "base_2001": ("28558f8239bac512a824ba118afacb9d9c0cd1d66d502267578ac93b305ff7ff", 25),
    "mhm_2023": ("db520449a714a687f9ee50a7f98ed58b2357ce61b39feba4ebae45ab4b651f37", 26),
}
ID = r"\d+(?:\.\d+)*"
SEP = r"(?:\s*,\s*|\s+(?:à|et|ou)\s+)"
GROUP = ID + r"(?:" + SEP + ID + r")*"
CITE = re.compile(r"\barticles?\s+(" + GROUP + r")", re.I)
ALL = re.compile(r"\barticles?\b", re.I)
QUAL = re.compile(r"\bparagraphes? (\d+(?:" + SEP + r"\d+)*) de l[’']article (" + ID + r")\b", re.I)
H = re.compile(r"^(" + ID + r")\.\s*(.*)$")
P = re.compile(r"^(\d+)[º°]\s+(.+)$")
TERM = re.compile(r"(" + ID + r")(?:\s+à\s+(" + ID + r"))?")
REPEAL = re.compile(r"^\(?abrogé\)?[.;]?$",re.I)

# Edition-specific printed rows. Identify the clause and offence history before
# reading its numbers. An unexpected layout requires checking the source again.
TARIFF_CLAUSES = {
    ("76", "opening"): ("Article76", "Commet une infraction et est passible d'une amende de"),
    ("78", "opening"): ("Article78", "Commet une infraction et est passible d'une amende de"),
    ("89", "1"): ("Article89First", "1º pour une première infraction, d'une amende de"),
    ("89", "2"): ("Article89Repeat", "2º pour une première récidive, d'une amende de"),
    ("89", "3"): ("Article89Additional", "3º pour toute récidive additionnelle, d'une amende de"),
}


def printed_tariffs(parts):
    rows = []
    for (article, item), (_, wording) in TARIFF_CLAUSES.items():
        pattern = re.compile(re.escape(wording) + r" (\d+) \$ à (\d+) \$\s*[:;.]")
        matches = [(page, match) for page, line in parts[article]
                   if (match := pattern.fullmatch(line))]
        if len(matches) != 1:
            raise ValueError(f"Expected one printed tariff in article {article}, {item}")
        page, match = matches[0]
        low, high = map(int, match.groups())
        if low > high:
            raise ValueError(f"Reversed tariff endpoints in article {article}, {item}")
        rows.append(("mhm_2023", article, item, page, low, high))
    return rows

def get_articles(path, ed):
    digest, pages = PINS[ed]
    source = path.read_bytes()
    if hashlib.sha256(source).hexdigest() != digest:
        raise ValueError(f"Wrong edition for {ed}")
    import pymupdf
    parts, heads, active = {}, {}, None
    appendix = []
    with pymupdf.open(stream=source, filetype="pdf") as doc:
        if len(doc) != pages:
            raise ValueError(f"{ed}: expected {pages} pages, found {len(doc)}")
        for page, p in enumerate(doc, 1):
            for raw in p.get_text(sort=True).splitlines():
                line = " ".join(raw.split()).replace("\uf0b0", "°")
                if not line or line.startswith(("RÈGLEMENTS REFONDUS DE LA VILLE", "2 février 2001", "C-4.1 /", "maj 04-2023")):
                    continue
                if ed == "base_2001" and page < 4:
                    continue  # contents
                if line == "(a. 8)":
                    appendix.append(page)
                if ed == "mhm_2023" and page > 23:
                    continue  # annex and amendment history follow the last numbered article
                m = H.fullmatch(line)
                if m:
                    active, line = m.groups()
                    if active in heads:
                        raise ValueError(f"{ed}, page {page}: duplicate article {active}")
                    heads[active] = (page, "repealed" if REPEAL.fullmatch(line) else "text")
                    parts[active] = []
                elif line.startswith(("___","(C-4.1-")) or re.match(r"^\(?\d\d-\d{3},",line):
                    active = None  # legislative history is separately typeset
                    continue
                if active:
                    parts[active].append((page,line))
    if len(appendix) != 1:
        raise ValueError(f"{ed}: expected one annex citation to article 8, found {len(appendix)}")
    ids = list(heads)
    if ids != sorted(ids, key=article_key):
        raise ValueError(f"{ed}: article headings out of sequence")
    return heads, parts, appendix[0]

def classify_external(suffix, src, id_):
    if suffix.startswith(" du Code"):
        return "Québec Highway Safety Code"
    if suffix.startswith(" du Règlement"):
        if (src, id_) not in {("2", "2"), ("86", "46")}:
            raise ValueError(f"Unexpected external regulation citation from article {src} to {id_}")
        return {"2":"Québec vehicle registration regulation","86":"Montréal O-0.1"}[src]
    return None

def article_key(label):
    return tuple(map(int, label.split(".")))


def skating_alinea(ed, parts):
    """The two pinned layouts give art. 24 two single-sentence alinéas.

    Extract only the qualified skater citation in art. 76 and its destination.
    Sentence boundaries here agree with paragraph starts in both source PDFs.
    Reject changes to that layout instead of treating sentences as alinéas generally.
    """
    lines = parts["76"]
    source = " ".join(line for _, line in lines)
    pattern = (r"(\d+)[°º] un piéton qui contrevient au premier alinéa de l[’']article (" + ID +
               r") et une personne en patins à roulettes qui contrevient au (deuxième) alinéa de cet article\b")
    matches = list(re.finditer(pattern, source))
    if len(matches) != 1:
        raise ValueError(f"{ed}: expected one qualified skater citation in article 76")
    match = matches[0]
    item, target, ordinal = match.groups()
    source_starts = [0]
    for _, line in lines:
        source_starts.append(source_starts[-1] + len(line) + 1)
    source_page = lines[bisect.bisect_right(source_starts, match.start(3)) - 1][0]
    # Confirm the printed paragraph boundary: a sentence ends at a line break
    # and a new sentence starts on the next line. This is true once in art. 24.
    target_lines = parts[target]
    breaks = [i for i in range(1, len(target_lines)) if target_lines[i-1][1].endswith(".")
              and target_lines[i][1][:1].isupper()]
    if len(breaks) != 1:
        raise ValueError(f"{ed}: unexpectedly formatted paragraphs in target {target}")
    start = breaks[0]
    words = " ".join(line for _, line in target_lines[start:]).split()
    return (ed, "76", int(item), source_page, target, {"deuxième": 2}[ordinal],
            target_lines[start][0], " ".join(words[:8]), " ".join(words[-5:]))


def extract(path, ed):
    heads,parts,annex_page = get_articles(path,ed)
    ids = list(heads)
    edges,ext,quals = [],[],[]
    for src, ls in parts.items():
        body = " ".join(l for _,l in ls)
        starts, offset = [], 0
        for _,line in ls:
            starts.append(offset)
            offset += len(line)+1
        def page(ix): return ls[bisect.bisect_right(starts,ix)-1][0]

        seen = set()
        for m in CITE.finditer(body):
            seen.add(m.start())
            group, pg = m[1], page(m.start())
            external = classify_external(body[m.end():],src,group)
            if external:
                ext.append((ed,src,pg,group,external))
                continue
            for term in TERM.finditer(group):
                a,b = term.groups()
                targets = article_range_targets(ids, a, b) if b else [a]
                edges.extend((ed,src,pg,t,"range" if b else "number") for t in targets)

        # A demonstrative points to the previously named article 24, not the enclosing
        # article 76. These are the only two non-numeric article mentions in each text.
        for m in re.finditer(r"(présent|cet) (article)\b",body,re.I):
            seen.add(m.start(2))
            if m[1].lower()=="présent":
                if src != "58":
                    raise ValueError(f"{ed}, article {src}: unexpected présent article")
                t=src
            else:
                prior = list(CITE.finditer(body[:m.start()]))
                if src != "76" or not prior or prior[-1][1] != "24" or (
                    "deuxième alinéa" not in body[prior[-1].end():m.start()]
                ):
                    raise ValueError(f"{ed}, article {src}: unexpected antecedent for cet article")
                t=prior[-1][1]
            edges.append((ed,src,page(m.start(2)),t,m[1].lower()))
        if seen != {m.start() for m in ALL.finditer(body)}:
            raise ValueError(f"{ed}, article {src}: unclassified article mention")

        # Find explicit numbered paragraph lists immediately followed by an article ID.
        # The second page map accounts for removing ordinal glyphs before matching.
        plain = re.sub(r"(?<=\d)[º°]","",body)
        for m in QUAL.finditer(plain):
            group,target = m.groups()
            if classify_external(plain[m.end():],src,target):
                continue
            # Only these articles are known to use unique numbered paragraph markers.
            if target not in {"3", "4", "22", "30", "72"}:
                raise ValueError(f"{ed}, article {src}: unexpected numbered paragraph target {target}")
            markers={}
            for pg,line in parts[target]:
                pp=P.fullmatch(line)
                if pp:
                    num, words=pp.groups()
                    if num in markers:
                        raise ValueError(f"{ed}, article {target}: ambiguous paragraph number {num}")
                    markers[num]=(pg,"repealed" if REPEAL.fullmatch(words) else "text")
            # Align this match back to the original article for page evidence.
            pos = sum(len(re.sub(r"(?<=\d)[º°]",""," ".join(l for _,l in ls[:i+1]))) < m.start()+1 for i in range(len(ls)))
            for term in TERM.finditer(group):
                a,b=term.groups()
                numbers=range(int(a),int(b or a)+1)
                for n in numbers:
                    pg,status=markers.get(str(n),("", "missing"))
                    quals.append((ed,src,ls[pos][0],target,n,pg,status))
    edges.append((ed,"Annex A",annex_page,"8","annex shorthand"))
    tariffs = printed_tariffs(parts) if ed == "mhm_2023" else []
    return heads,edges,ext,quals,[skating_alinea(ed, parts)],tariffs

def counts(h,e,x,q,alineas,tariffs):
    dead={n for n,(_,s) in h.items() if s=="repealed"}
    return dict(articles=len(h),numbered_insertions=[n for n in h if "." in n],repealed_articles=sorted(dead,key=article_key),
                internal_mentions_expanded=len(e),distinct_internal_pairs=len({(s,t) for _,s,_,t,_ in e}),
                named_external_citations=len(x),missing_article_targets=[r for r in e if r[3] not in h],
                repealed_article_targets=[r for r in e if r[3] in dead],
                traced_skater_alinea_refs=len(alineas),printed_fine_ranges_extracted=len(tariffs),
                explicit_paragraph_targets=len(q),missing_or_repealed_paragraph_targets=[r for r in q if r[-1]!="text"])

def table(fields,rows):
    f=io.StringIO()
    w=csv.writer(f,lineterminator="\n");w.writerow(fields);w.writerows(rows)
    return f.getvalue()

def string(s): return json.dumps(str(s),ensure_ascii=False)
def literal(items):
    return "[\n"+",\n".join("  "+", ".join(items[i:i+5]) for i in range(0,len(items),5))+"\n]"
def make_lean(data):
    buf=["import Std\n\n/-! Generated from the February 2001 consolidation and the April 2023 Mercier–Hochelaga-Maisonneuve consolidation.\n    See notes/traffic.md for source pins, scope and the paragraph findings. -/\nnamespace MontrealLaw.Traffic\n",
         """structure AlineaRef where
  sourceArticle : String
  sourceItem : Nat
  targetArticle : String
  targetAlinea : Nat
  targetOpening : String
  targetEnding : String
  deriving DecidableEq"""]
    for ed,p in zip(PINS,["base","mhm"]):
        heads,edges,_,quals,alineas,tariffs=data[ed]
        for _,article,item,page,low,high in tariffs:
            name, _ = TARIFF_CLAUSES[article,item]
            buf.append(f"/-- Article {article}, {item}, PDF p. {page}. Endpoints in dollars. -/\n"
                       f"abbrev {p}{name}Dollars : Nat × Nat := ({low}, {high})")
        buf.append(f"def {p}Articles : List (String × Bool) := "+literal(["("+string(n)+", "+str(s=="repealed").lower()+")" for n,(_,s) in heads.items()]))
        buf.append(f"def {p}Refs : List (String × String) := "+literal(["("+string(s)+", "+string(t)+")" for _,s,_,t,_ in edges]))
        # Retain statuses and source/target for all checked paragraph citations.
        buf.append(f"def {p}Paragraphs : List (String × String × Nat × String) := "+literal(
            ["("+string(s)+", "+string(t)+", "+str(n)+", "+string(result)+")" for _,s,_,t,n,_,result in quals]))
        buf.append(f"def {p}SkaterRefs : List AlineaRef := "+literal(
            [f"⟨{string(s)}, {item}, {string(target)}, {alinea}, {string(opening)}, {string(ending)}⟩"
             for _,s,item,_,target,alinea,_,opening,ending in alineas]))
    buf.append("""def badArticleRefs (a : List (String × Bool)) (r : List (String × String)) :=
  r.filter (fun edge => !a.contains (edge.2, false))
def badParagraphRefs (r : List (String × String × Nat × String)) :=
  r.filter (fun x => x.2.2.2 != "text")
set_option maxRecDepth 12000
set_option maxHeartbeats 5000000

theorem distinct_article_ids :
    (baseArticles.map Prod.fst).Nodup ∧ (mhmArticles.map Prod.fst).Nodup := by decide
theorem heading_counts : baseArticles.length = 89 ∧ mhmArticles.length = 96 := by decide
theorem no_broken_article_links :
    badArticleRefs baseArticles baseRefs = [] ∧ badArticleRefs mhmArticles mhmRefs = [] := by decide
theorem broken_numbered_paragraph_links :
    badParagraphRefs baseParagraphs = [] ∧
    badParagraphRefs mhmParagraphs = [("30", "3", 5, "repealed")] := by decide
theorem same_towing_article_different_status :
    ("69", false) ∈ baseArticles ∧ ("69", true) ∈ mhmArticles := by decide
/-- The same penalty cites the second alinéa in each edition. The source text at that
    location has changed. Only the extracted words are compared here. -/
theorem skating_reference_kept_while_destination_changed :
    baseSkaterRefs = [⟨"76", 2, "24", 2, "Les personnes qui circulent en patins à roulettes",
      "à la circulation des bicyclettes."⟩] ∧
    mhmSkaterRefs = [⟨"76", 2, "24", 2, "Malgré l’alinéa précédent, il est permis de circuler",
      "pied sur un sentier polyvalent."⟩] := by decide

theorem new_penalty_points_to_new_skating_rule :
    ("76", "24") ∈ baseRefs ∧ ("76", "24") ∈ mhmRefs ∧
    ("89", "24.1") ∈ mhmRefs ∧ ("24.1", false) ∈ mhmArticles := by decide

end MontrealLaw.Traffic""")
    return "\n\n".join(buf)+"\n"

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("base",type=Path);ap.add_argument("borough",type=Path);ap.add_argument("--write",action="store_true")
    args=ap.parse_args()
    import pymupdf
    if pymupdf.__version__!="1.26.5":raise SystemExit("Use PyMuPDF 1.26.5 to reproduce the text layout.")
    data={ed:extract(path,ed) for ed,path in zip(PINS,[args.base,args.borough])}
    stats={"source_pins":{ed:{"pdf_sha256":d,"pdf_pages":n} for ed,(d,n) in PINS.items()},
           "counts":{ed:counts(*v) for ed,v in data.items()}}
    tables={
        "traffic-articles":(("edition","article","pdf_page","status"),[(ed,n,pg,s) for ed,(h,*_) in data.items() for n,(pg,s) in h.items()]),
        "traffic-references":(("edition","source","pdf_page","target","kind"),[r for _,e,_,_,_,_ in data.values() for r in e]),
        "traffic-external":(("edition","source","pdf_page","target","external_instrument"),[r for _,_,x,_,_,_ in data.values() for r in x]),
        "traffic-paragraphs":(("edition","source","source_pdf_page","target_article","target_numbered_paragraph","target_pdf_page","target_status"),
           [r for _,_,_,q,_,_ in data.values() for r in q]),
        "traffic-alineas":(("edition","source","source_numbered_paragraph","source_pdf_page","target_article","target_alinea","target_pdf_page","target_opening","target_ending"),
           [r for _,_,_,_,rows,_ in data.values() for r in rows]),
        "traffic-tariffs":(("edition","article","item","pdf_page","min_dollars","max_dollars"),
           [r for *_,rows in data.values() for r in rows])}
    outputs={f"results/{name}.csv":table(*v) for name,v in tables.items()}
    outputs.update({"results/traffic.json":json.dumps(stats,ensure_ascii=False,indent=2)+"\n","MontrealLaw/Traffic.lean":make_lean(data)})
    for name,value in outputs.items():
        dest=ROOT/name
        if args.write:dest.write_bytes(value.encode())
        elif dest.read_bytes()!=value.encode():raise SystemExit("Generated output differs: "+name)
    print(json.dumps(stats,ensure_ascii=False))
if __name__=="__main__":main()
