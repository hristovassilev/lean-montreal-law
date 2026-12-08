import csv
import io
import json
import unittest

import catalogue as cat

A = '000000000000000000000009'
B = '000000000000000000000109'  # Shares A's low byte.
C = '00000000000000000000000a'  # Absent from fixture.

def row(record_id, references=''):
    return ['Titre; avec ponctuation', '', record_id, 'Règlement', '', '', '', '', references]

def snapshot(rows):
    out = io.StringIO(newline='')
    w = csv.writer(out, delimiter=';', lineterminator='\n')
    w.writerow(cat.FIELDS)
    w.writerows(rows)
    return ('\ufeff' + out.getvalue()).encode('utf-8')

def link(id_):
    return "{'id': '" + id_ + "'}"

class TestCatalogue(unittest.TestCase):
    def test_blank_fields_and_quoted_delimiter(self):
        rows, incoming, edges = cat.parse(snapshot([row(A)]))
        self.assertEqual(rows[A]['title_fr'], 'Titre; avec ponctuation')
        self.assertEqual((incoming, edges), ({}, []))

    def test_edges_preserve_multiplicity_and_self_links(self):
        blob = snapshot([row(A, ', '.join(map(link, [B, B, C, A]))), row(B)])
        generated = cat.generate(blob)
        s = json.loads(generated['results/catalogue.json'])
        self.assertEqual((s['records'], s['edges'], s['distinct_source_target_pairs']), (2,4,3))
        self.assertEqual((s['resolved_edges'], s['unresolved_edges'], s['self_links']), (3,1,1))
        self.assertEqual(s['distinct_unresolved_targets'], 1)
        self.assertEqual(s['top_incoming'][0]['id'], B)
        self.assertIn('⟨true, 2, 4, 1, 1, 1, 2⟩', generated['MontrealLaw/Catalogue.lean'])
        self.assertEqual(len(generated['results/catalogue-exceptions.csv'].splitlines()), 3)

    def test_unexpected_syntax_is_never_silently_dropped(self):
        for cell in [link(A)+' broken', 'garbage', ' ', "{'key': 'abc'}", "{'id':'123'}", link(A)+',']:
            with self.subTest(cell=cell), self.assertRaises(ValueError):
                cat.targets(cell)

    def test_bad_ids_duplicate_rows_or_missing_fields_stop_generation(self):
        for rows in [[row(A), row(A)], [row('A')], [row(A)[:-1]], [row(A)+['extra']]]:
            with self.subTest(rows=rows), self.assertRaises(ValueError):
                cat.parse(snapshot(rows))

    def test_empty_snapshot_and_stable_outputs(self):
        blob = snapshot([])
        self.assertEqual(cat.generate(blob), cat.generate(blob))
        self.assertEqual(json.loads(cat.generate(blob)['results/catalogue.json'])['records'], 0)
