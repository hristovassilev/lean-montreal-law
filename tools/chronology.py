#!/usr/bin/env python3
"""Audit reference cycles and chronological order among municipal catalogue records."""
import argparse
import collections
import datetime
import hashlib
import json
from pathlib import Path

from catalogue import parse

ROOT = Path(__file__).resolve().parents[1]
# A data-quality screen only. Keep the original export and raw comparisons intact.
MIN_ADOPTION_YEAR = 1800

def postorder(node, neighbours, seen):
    """DFS without using the Python recursion limit."""
    seen.add(node)
    stack, out = [(node, iter(neighbours[node]))], []
    while stack:
        key, it = stack[-1]
        for candidate in it:
            if candidate not in seen:
                seen.add(candidate)
                stack.append((candidate, iter(neighbours[candidate])))
                break
        else:
            out.append(key)
            stack.pop()
    return out

def multi_components(nodes, edges):
    """Kosaraju's algorithm. Include every known node and only resolved directed edges."""
    forward = collections.defaultdict(list)
    reverse = collections.defaultdict(list)
    for s, t in sorted(edges):
        forward[s].append(t)
        reverse[t].append(s)
    order, seen = [], set()
    for s in sorted(nodes):
        if s not in seen:
            order.extend(postorder(s, forward, seen))
    seen, groups = set(), []
    for s in reversed(order):
        if s not in seen:
            g = postorder(s, reverse, seen)
            if len(g)>1:
                groups.append(sorted(g))
    return sorted(groups,key=lambda group:(-len(group), group))

def generate(blob):
    rows, _, extracted = parse(blob)
    edges = {(s,t) for s,_,t in extracted if t in rows}
    dates = {s:datetime.date.fromisoformat(r['adoptionDate']) if r['adoptionDate'] else None
             for s,r in rows.items()}
    flagged = {s for s, date in dates.items() if date is not None and date.year < MIN_ADOPTION_YEAR}
    classified, retained, excluded = (collections.Counter() for _ in range(3))
    later = []
    for s,t in sorted(edges):
        if dates[s] is None or dates[t] is None:
            status='missing_date'
        elif dates[s]<dates[t]:
            status='target_later'
            later.append((s,t))
        elif dates[s]==dates[t]:
            status='same_date'
        else:
            status='target_earlier'
        classified[status] += 1
        bucket = excluded if s in flagged or t in flagged else retained
        bucket[status] += 1
    groups = multi_components(rows, edges)
    def describe(id_):
        r=rows[id_]
        return {'id':id_,'title_fr':r['title_fr'],'adoption_date':r['adoptionDate']}
    return {'source_sha256':hashlib.sha256(blob).hexdigest(),
            'resolved_distinct_edges':len(edges),
            'adoption_date_comparison':dict(sorted(classified.items())),
            'adoption_date_sensitivity': {
                'minimum_adoption_year_inclusive': MIN_ADOPTION_YEAR,
                'flagged_record_count': len(flagged),
                'flagged_records': [dict(describe(s), coming_into_force_date=rows[s]['comingIntoForceDate'])
                                    for s in sorted(flagged, key=lambda s: (dates[s], s))],
                'excluded_resolved_distinct_edges': sum(excluded.values()),
                'excluded_comparison': dict(sorted(excluded.items())),
                'retained_resolved_distinct_edges': sum(retained.values()),
                'retained_comparison': dict(sorted(retained.items())),
                'retained_later_edges_target_title_contains_codification': sum(
                    s not in flagged and t not in flagged and 'codification' in rows[t]['title_fr'].casefold()
                    for s, t in later),
            },
            'later_edges_target_title_contains_codification':sum(
                'codification' in rows[t]['title_fr'].casefold() for s,t in later),
            'later_edges':[{'source_id':s,'target_id':t,'source_adoption':rows[s]['adoptionDate'],
                            'target_adoption':rows[t]['adoptionDate']} for s,t in later],
            'reciprocal_distinct_pairs':sum(s<t and (t,s) in edges for s,t in edges),
            'multirecord_components':[
                {'size':len(g),'members':[describe(s) for s in sorted(g,key=lambda s: (rows[s]['adoptionDate'],s))],
                 'within_component_edges':[[s,t] for s in g for t in g if (s,t) in edges]}
                for g in groups]}

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--check',action='store_true')
    args=ap.parse_args()
    out=ROOT/'results/chronology.json'
    data=generate((ROOT/'data/catalogue.csv').read_bytes())
    content=(json.dumps(data,indent=2,ensure_ascii=False)+'\n').encode()
    if args.check:
        if out.read_bytes()!=content:
            raise SystemExit('Chronology snapshot mismatch')
        print('Chronology matches the snapshot.')
    else:
        out.write_bytes(content)
        print('Chronology regenerated.')
if __name__=='__main__':main()
