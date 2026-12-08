#!/usr/bin/env python3
"""Look up bylaw records and follow a record's links in the archived municipal export."""
import argparse
import json
import unicodedata
from catalogue import ROOT, parse, targets

URL = "https://montreal.ca/reglements-municipaux/recherche/"

def fold(text):
    return ''.join(c for c in unicodedata.normalize('NFD', text.casefold())
                   if not unicodedata.combining(c))

def search(rows, text, territory=''):
    query, area = fold(text), fold(territory)
    return [key for key, r in rows.items()
            if (query in fold(r['title_fr']) or query in fold(r['title_en']))
            and area in fold(r['geographicalApplication'])]

def card(rows, key):
    r = rows.get(key)
    if r is None:
        return {'id': key, 'inSnapshot': False}
    return {'id': key, 'inSnapshot': True, 'title': r['title_fr'],
            'territory': r['geographicalApplication'], 'type': r['type'],
            'authority': r['competentAuthority'], 'cityRecord': URL + key}

def inspect(rows, incoming, key):
    r = rows.get(key)
    return {'record': card(rows, key),
            'listedTargets': [card(rows, x) for x in targets(r['modifiedBylaws'])] if r else [],
            'recordsLinkingHere': [card(rows, x) for x in incoming.get(key, [])]}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    g = p.add_mutually_exclusive_group(required=True)
    g.add_argument('--search', help='literal substring in either title, accents ignored')
    g.add_argument('--id', help='inspect this ID, including an absent ID cited by other records')
    p.add_argument('--territory', default='', help='substring of the published territory field, for title search')
    p.add_argument('--limit', type=int, default=8, help='display limit per group in text mode')
    p.add_argument('--json', action='store_true', help='return every matching record')
    a = p.parse_args()
    if a.limit < 0: p.error('--limit must be nonnegative')
    if a.territory and a.id: p.error('--territory filters title searches only')
    rows, inc, _ = parse((ROOT/'data/catalogue.csv').read_bytes())
    if a.id:
        if a.id not in rows and a.id not in inc: p.error('ID is neither a record nor a declared target')
        result = inspect(rows, inc, a.id)
    else:
        result = {'matches': [card(rows, k) for k in search(rows, a.search, a.territory)]}
    if a.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
        return
    def show(card):
        print(f"  {card['id']}   {card.get('title','[target absent from snapshot]')}   {card.get('territory','')}")
        if card.get('cityRecord'): print(f"    {card['cityRecord']}")
    if 'record' in result: show(result.pop('record'))
    for label, group in result.items():
        print(f"{label} ({len(group)})")
        for item in group[:a.limit]: show(item)
        if len(group) > a.limit: print(f"  … {len(group)-a.limit} more. Use --json for all results.")

if __name__ == '__main__':
    main()
