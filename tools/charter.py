#!/usr/bin/env python3
"""Inventory printed section numbers and two editorial markers in official C-11.4 EPUBs."""
import argparse
from collections import Counter
import csv
import hashlib
import io
import json
from pathlib import Path
import posixpath
import re
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
EPUB_SHA256 = {
    'fr': 'd57391e4430dddd27c513eeed969612bec08adc24be660535de6287992200fb1',
    'en': 'a675ea657ad9eaa83b01b9fcb73984ee6b81dce3f295006566935e5d18edc0fd',
}

def pinned_epub(path, language):
    """Verify the bytes that both Charter extractors will actually read."""
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != EPUB_SHA256[language]:
        raise SystemExit(f'{language} edition hash differs from the pinned snapshot; review the edition date and source before updating.')
    return io.BytesIO(data), digest


MARKS = {
    'fr': {'(Abrogé).': 'repealed', '(Remplacé).': 'replaced'},
    'en': {'(Repealed).': 'repealed', '(Replaced).': 'replaced'},
}
NS = {'x': 'http://www.w3.org/1999/xhtml', 'n': 'http://www.daisy.org/z3986/2005/ncx/',
      'p': 'http://www.idpf.org/2007/opf', 'd': 'http://purl.org/dc/elements/1.1/'}


def flatten(el):
    return ' '.join(''.join(el.itertext()).split())


def read_epub(path, language):
    rows, parts = [], []
    with zipfile.ZipFile(path) as epub:
        opf = ET.fromstring(epub.read('OPF/content.opf'))
        if opf.findtext('.//d:language', namespaces=NS) != language:
            raise ValueError(f'Expected {language} edition')
        toc = ET.fromstring(epub.read('OPF/toc.ncx'))
        nav = toc.findall('./n:navMap/n:navPoint', NS)
        manifest = {el.get('id'): el.get('href') for el in opf.findall('./p:manifest/p:item', NS)}
        spine = [manifest[el.get('idref')] for el in opf.findall('./p:spine/p:itemref', NS)]
        toc_files = [p.find('./n:content', NS).get('src').partition('#')[0] for p in nav]
        if spine != ['cover.xhtml', *toc_files]:
            raise ValueError('Contents omit or reorder a reading-order document')
        for point in nav:
            heading = flatten(point.find('./n:navLabel/n:text', NS))
            src = point.find('./n:content', NS).get('src')
            name = src.split('#')[0]
            ch = re.match(r'^(?:CHAPTER|CHAPITRE)\s+([IVX]+)\b', heading.upper())
            sched = re.match(r'^(?:SCHEDULE|ANNEXE)\s+([A-Z])\b', heading.upper())
            if ch:
                part, scope = 'Chapter ' + ch[1], 'main'
            elif sched:
                part = scope = 'Schedule ' + sched[1]
            elif heading.upper() in ('REPEAL SCHEDULES', 'ANNEXES ABROGATIVES'):
                part = scope = 'repeal notices'
            elif not parts and '#' not in src:
                part = scope = 'preamble'
            else:
                raise ValueError(f'Unrecognized heading: {heading}')
            page = ET.fromstring(epub.read(posixpath.join('OPF', name)))
            parents = {c:e for e in page.iter() for c in e}
            collected = []
            for el in page.iter():
                if 'margin-right: 4mm' not in el.get('style', ''):
                    continue
                label = flatten(el)
                if not re.fullmatch(r'\d+(?:\.\d+)*\.', label):
                    raise ValueError(f'Unrecognized printed section designation {label} in {name}')
                designation = label[:-1]
                par = parents[el]
                stripped = flatten(par)
                if not stripped.startswith(label):
                    raise ValueError(f'Label {label} does not open paragraph in {name}')
                opening = stripped[len(label):].strip()
                if ch:
                    anchor = par
                    while anchor in parents and not re.fullmatch(r'se:[\d_]+', anchor.get('id', '')):
                        anchor = parents[anchor]
                    section_anchor = anchor.get('id', '')
                    expected = 'se:' + designation.replace('.', '_')
                    if section_anchor != expected:
                        raise ValueError((section_anchor, expected))
                collected.append(designation)
                rows.append((scope, part, designation, next((v for k, v in MARKS[language].items() if opening.startswith(k)), 'unmarked')))
            if ch:
                tagged = [el.get('id')[3:].replace('_', '.') for el in page.iter()
                          if re.fullmatch(r'se:[\d_]+', el.get('id', ''))]
                if tagged != collected:
                    raise ValueError(f'Tagged and printed sections disagree in {part}')
                # The main body's NCX is a separate index of article anchors.
                toc_numbers = []
                for dest in point.findall('.//n:content', NS):
                    ref = dest.get('src').partition('#')[2]
                    if re.fullmatch(r'se:[\d_]+', ref):
                        toc_numbers.append(ref[3:].replace('_', '.'))
                if toc_numbers != [n for n in collected if n in set(toc_numbers)]:
                    raise ValueError(f'EPUB navigation order and printed numbers disagree in {part}')
            parts.append({'part': part, 'printed_labels': len(collected), 'member': name})
        if len({(scope, number) for scope, _, number, _ in rows}) != len(rows):
            raise ValueError(f'Duplicate section within scope in {language}')
    return rows, parts


def list_code(items):
    quoted = [json.dumps(item) for item in items]
    return '[\n  ' + ',\n  '.join(', '.join(quoted[i:i+12]) for i in range(0, len(quoted), 12)) + '\n]'


def lean(rows):
    out = ['import Std', '', '/-! Generated by tools/charter.py from two independent official EPUBs. -/',
           'namespace MontrealLaw.Charter', '', 'set_option maxRecDepth 4096',
           'set_option maxHeartbeats 2000000', '']
    for lang, vals in rows.items():
        for suff, scope in [('Main', 'main'), ('ScheduleC', 'Schedule C')]:
            out += [f'def {lang}{suff} : List String := ' + list_code(
                [n for s, _, n, _ in vals if s == scope]), '']
        for suffix, status in [('Replaced', 'replaced'), ('Repealed', 'repealed')]:
            out += [f'def {lang}{suffix} : List String := ' + list_code(
                [s + '/' + n for s, _, n, m in vals if m == status]), '']
    out += ['theorem same_section_order : frMain = enMain ∧ frScheduleC = enScheduleC := ⟨rfl, rfl⟩', '',
            'theorem numbered_sections : frMain.length = 349 ∧ frScheduleC.length = 346 := by decide', '',
            '/-- Qualified designations whose printed editorial classification changes. -/',
            'def reportedDifferences : List String := ["Schedule C/220.2", "Schedule C/220.3", "Schedule C/220.4"]', '',
            'theorem only_marker_differences :',
            '    frReplaced.filter (fun s => !enReplaced.contains s) = reportedDifferences ∧',
            '    enRepealed.filter (fun s => !frRepealed.contains s) = reportedDifferences ∧',
            '    enReplaced.filter (fun s => !frReplaced.contains s) = [] ∧',
            '    frRepealed.filter (fun s => !enRepealed.contains s) = [] := by decide', '',
            'end MontrealLaw.Charter', '']
    return '\n'.join(out)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('fr', type=Path)
    ap.add_argument('en', type=Path)
    ap.add_argument('--check', action='store_true')
    a = ap.parse_args()
    seq, report = {}, {'edition_date': '2026-10-15', 'editions': {}}
    # A changed edition must be explicitly reviewed before being presented as this snapshot.
    buf = io.StringIO()
    w = csv.writer(buf, lineterminator='\n')
    w.writerow(['language', 'scope', 'part', 'designation', 'marker'])
    for lang, path in (('fr', a.fr), ('en', a.en)):
        data, digest = pinned_epub(path, lang)
        rows, parts = read_epub(data, lang)
        seq[lang] = rows
        w.writerows((lang, *row) for row in rows)
        report['editions'][lang] = {'sha256': digest, 'parts': parts, 'counts': dict(Counter(r[3] for r in rows))}
    fr, en = seq['fr'], seq['en']
    keys = lambda rows: [r[:3] for r in rows]
    if keys(fr) != keys(en):
        raise ValueError('Section order/scope differs between the pinned editions')
    report['scope_and_designation_sequence_equal'] = True
    report['section_count_per_edition'] = len(fr)
    main_ids = {r[2] for r in fr if r[0] == 'main'}
    schedule_ids = {r[2] for r in fr if r[0] == 'Schedule C'}
    report['bare_numbers_reused_across_scopes'] = len(main_ids & schedule_ids)
    report['marker_differences'] = [dict(scope=l[0], designation=l[2], fr=l[3], en=r[3])
                                    for l, r in zip(fr, en) if l[3] != r[3]]
    outputs = {'data/charter-sections.csv': buf.getvalue(),
               'results/charter-sections.json': json.dumps(report, indent=2, ensure_ascii=False)+'\n',
               'MontrealLaw/Charter.lean': lean(seq)}
    for f, text in outputs.items():
        p = ROOT / f
        if a.check:
            if p.read_bytes() != text.encode(): raise SystemExit(f'Output differs: {f}')
        else: p.write_bytes(text.encode())
    print(f"{len(fr)} section labels per edition; {len(report['marker_differences'])} marker differences.")


if __name__ == '__main__':
    main()
