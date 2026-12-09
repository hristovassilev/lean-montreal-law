#!/usr/bin/env python3
"""Reproduce tagged external chapter citations in two official Charter EPUB files."""
import argparse
import collections
import csv
import io
import json
import re
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from charter import pinned_epub

ROOT = Path(__file__).resolve().parents[1]
X = '{http://www.w3.org/1999/xhtml}'
TARGET = re.compile(r'www\.legisquebec\.gouv\.qc\.ca/fr/showDoc/cs/([A-Z][A-Z0-9.-]+)\?(langCont=en)?&digest=')

def citation_chapter(lang, literal, raw):
    """Check what the reader sees against the chapter encoded in the raw href."""
    match = TARGET.fullmatch(raw)
    if not match or (match[2] is not None) != (lang == 'en'):
        raise ValueError(f'Unrecognized {lang} chapter href: {raw!r}')
    heading = {'fr': 'chapitre', 'en': 'chapter'}[lang]
    if literal.replace('‐', '-') != f'{heading} {match[1]}':
        raise ValueError(f'Visible citation {literal!r} disagrees with {raw!r}')
    return match[1]


def extract(path, lang):
    rows = []
    with zipfile.ZipFile(path) as z:
        for f in sorted(z.namelist(),key=lambda x:int(m[1]) if (m:=re.fullmatch(r'OPF/page(\d+)\.xhtml', x)) else -1):
            if not f.endswith('.xhtml'):
                continue
            root = ET.fromstring(z.read(f))
            parents = {c:p for p in root.iter() for c in p}
            scope, designation, within = None, None, collections.Counter()
            for el in root.iter():
                id_ = el.get('id','')
                if m:=re.fullmatch(r'se:(\d+(?:_\d+)*)',id_):
                    scope, designation = 'main', m[1].replace('_','.')
                if id_.startswith('sc-nb:'):
                    scope = {'sc-nb:3':'schedule C', 'sc-nb:6':'repeal notices'}.get(id_,'other schedule')
                    designation = ''
                if scope=='schedule C' and 'margin-right: 4mm' in el.get('style',''):
                    text = ''.join(el.itertext()).strip()
                    if not re.fullmatch(r'\d+(?:\.\d+)*\.', text):
                        raise ValueError(('unrecognized Schedule C designation',f,text))
                    designation = text[:-1]
                if el.tag != X+'a' or 'href' not in el.attrib:
                    continue
                raw = el.attrib['href']
                literal=' '.join(''.join(el.itertext()).split())
                target = citation_chapter(lang, literal, raw)
                if scope=='main':
                    node = el
                    while node in parents and not re.fullmatch(r'se:\d+(?:_\d+)*', node.get('id','')):
                        node = parents[node]
                    if node.get('id')!='se:'+designation.replace('.','_'):
                        raise ValueError(('link outside its designated article',f,designation))
                elif scope=='schedule C':
                    if not designation:
                        raise ValueError(('undesignated schedule reference',f,raw))
                elif scope!='repeal notices':
                    raise ValueError(('unrecognized source container',f,raw))
                within[scope, designation]+=1
                rows.append((lang,f,scope,designation,within[scope,designation],target,literal,raw))
    return rows

def csvout(rows):
    buf=io.StringIO(newline='')
    w=csv.writer(buf,lineterminator='\n')
    w.writerow(['language','xhtml_part','source_scope','designation','occurrence_in_source','target_chapter','link_label','epub_href'])
    w.writerows(rows)
    return buf.getvalue()

def key(r):
    return r[2], r[3], r[5]

def leanstr(s):
    return json.dumps(s,ensure_ascii=False)

def ll(rows):
    return '[\n  '+',\n  '.join('('+', '.join(map(leanstr, parts))+')' for parts in rows)+'\n]'

def generate(fr,en):
    sources = {lang: pinned_epub(path, lang) for lang, path in [('fr', fr), ('en', en)]}
    rows = {lang: extract(data, lang) for lang, (data, _) in sources.items()}
    return generate_from_rows(rows, {lang: digest for lang, (_, digest) in sources.items()})


def generate_from_rows(rs, hashes):
    for lang, rows in rs.items():
        for row in rows:
            if row[0] != lang or citation_chapter(lang, row[6], row[7]) != row[5]:
                raise ValueError(f'Inconsistent chapter citation in {row[1]} at {row[3]}')
    keys={l:[key(r) for r in arr] for l,arr in rs.items()}
    multisets={l:collections.Counter(k) for l,k in keys.items()}
    extra = {l:list((multisets[l]-multisets[other]).elements()) for l,other in [('fr','en'),('en','fr')]}
    # Lean cancellation returns unmatched occurrences in their original list order.
    for l, other in [('fr','en'),('en','fr')]:
        rem=keys[l].copy()
        for k in keys[other]:
            if k in rem:
                rem.remove(k)
        if collections.Counter(extra[l]) != collections.Counter(rem):
            raise ValueError(f'Inconsistent unmatched occurrences in {l}')
        extra[l]=rem
    def extras(x): return [list(p) for p in x]
    summary={'source_sha256':hashes,
             'href_counts':{l:len(rows) for l,rows in rs.items()},
             'scope_counts':{l:dict(collections.Counter(row[2] for row in arr)) for l,arr in rs.items()},
             'distinct_target_chapters':{l:len({r[5] for r in arr}) for l,arr in rs.items()},
             'exclusive_tag_occurrences_after_matching':{l:extras(x) for l,x in extra.items()}}
    src='''-- Generated by tools/charter-links.py. The CSV records the original href and source.
namespace MontrealLaw.CharterLinks

abbrev Citation := String × String × String

/-- Multiset subtraction. Each token on the right cancels one occurrence on the left. -/
def remaining (left right : List Citation) : List Citation :=
  right.foldl (fun rest cite => rest.erase cite) left

set_option maxRecDepth 8192
set_option maxHeartbeats 4000000

'''
    for l in ['fr','en']:
        src+=f'def {l} : List Citation := '+ll(keys[l])+'\n\n'
    src+=f'theorem lengths : fr.length = {len(rs["fr"])} ∧ en.length = {len(rs["en"])} := by decide\n\n'
    for l,other in [('fr','en'),('en','fr')]:
        src+=f'theorem {l}_extra : remaining {l} {other} = '+ll(extra[l])+' := by decide\n\n'
    src+='end MontrealLaw.CharterLinks\n'
    return {'data/charter-links.csv':csvout(rs['fr']+rs['en']),
            'results/charter-links.json':json.dumps(summary,indent=2,ensure_ascii=False)+'\n',
            'MontrealLaw/CharterLinks.lean':src}

def main():
    a=argparse.ArgumentParser(description=__doc__)
    a.add_argument('fr',type=Path);a.add_argument('en',type=Path);a.add_argument('--check',action='store_true')
    args=a.parse_args()
    for name,content in generate(args.fr,args.en).items():
        p=ROOT/name
        if args.check:
            if p.read_bytes()!=content.encode():
                raise SystemExit('Reproduction mismatch: '+name)
        else:p.write_bytes(content.encode())
    print('Charter link outputs match.' if args.check else 'Charter link outputs generated.')

if __name__=='__main__': main()
