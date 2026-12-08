from collections import Counter
import csv
import io
import unittest

from catalogue import FIELDS, parse
from chronology import ROOT, generate, multi_components


def record(n, date, targets=(), title='Titre', start=''):
    id_for = lambda x: f'{x:024x}'
    return [title, '', id_for(n), 'Règlement', date, start, '', '',
            ', '.join("{'id': '" + id_for(t) + "'}" for t in targets)]


def analyze(*rows):
    fp = io.StringIO(newline='')
    writer = csv.writer(fp, delimiter=';', lineterminator='\n')
    writer.writerow(FIELDS)
    writer.writerows(rows)
    return generate(fp.getvalue().encode())


class TestChronology(unittest.TestCase):
    def test_cutoff_applies_to_either_endpoint_and_not_to_force_date(self):
        r = analyze(record(1, '1799-12-31', [2], start='2020-01-01'),
                    record(2, '1800-01-01', [1, 2, 3], start='0170-01-01'),
                    record(3, '1801-01-01', title='CODIFICATION'))
        self.assertEqual(r['adoption_date_comparison'], {'target_earlier': 1, 'same_date': 1, 'target_later': 2})
        filtered = r['adoption_date_sensitivity']
        self.assertEqual(filtered['minimum_adoption_year_inclusive'], 1800)
        self.assertEqual(filtered['flagged_record_count'], 1)
        self.assertEqual(filtered['flagged_records'][0]['adoption_date'], '1799-12-31')
        self.assertEqual(filtered['excluded_comparison'], {'target_earlier': 1, 'target_later': 1})
        self.assertEqual(filtered['retained_comparison'], {'same_date': 1, 'target_later': 1})
        self.assertEqual(filtered['retained_later_edges_target_title_contains_codification'], 1)
        self.assertEqual(len(r['later_edges']), 2)  # Raw evidence remains available.
        self.assertEqual(filtered['excluded_resolved_distinct_edges'] + filtered['retained_resolved_distinct_edges'], 4)

    def test_missing_values_and_edges_between_two_flagged_records(self):
        r = analyze(record(1, '0202-09-01', [1, 2, 3, 4]),
                    record(2, '1001-01-01', [1], title='Codification'),
                    record(3, '', [3, 5]), record(4, '1810-01-01'))
        f = r['adoption_date_sensitivity']
        self.assertEqual(f['excluded_resolved_distinct_edges'], 5)
        self.assertEqual(f['excluded_comparison'], {'same_date': 1, 'target_later': 2, 'missing_date': 1, 'target_earlier': 1})
        self.assertEqual(f['retained_comparison'], {'missing_date': 1})
        self.assertEqual([a['adoption_date'] for a in f['flagged_records']], ['0202-09-01', '1001-01-01'])
        self.assertEqual(r['later_edges_target_title_contains_codification'], 1)
        self.assertEqual(f['retained_later_edges_target_title_contains_codification'], 0)

    def test_resolved_distinct_cycles_and_stable_sort(self):
        a = record(1, '2000-01-01', [2, 2, 5])
        b = record(2, '2000-01-01', [1, 3])
        c = record(3, '', [3, 4])
        d = record(4, '2002-01-01')
        r = analyze(a, b, c, d)
        self.assertEqual(r['resolved_distinct_edges'], 5)
        self.assertEqual(r['reciprocal_distinct_pairs'], 1)
        self.assertEqual([g['size'] for g in r['multirecord_components']], [2])
        self.assertEqual(len(r['multirecord_components'][0]['within_component_edges']), 2)
        self.assertEqual(r['multirecord_components'], analyze(d, c, b, a)['multirecord_components'])
        self.assertEqual(r['adoption_date_sensitivity']['flagged_record_count'], 0)

    def test_empty_catalogue_and_invalid_calendar_date(self):
        self.assertEqual(analyze()['adoption_date_sensitivity']['retained_resolved_distinct_edges'], 0)
        with self.assertRaises(ValueError):
            analyze(record(1, '2002-02-30'))

    def test_path_does_not_hit_recursion_limit_and_detects_indirect_cycle(self):
        n = 2500
        edges = [(i, i + 1) for i in range(n - 1)] + [(n - 1, n - 3)]
        self.assertEqual(multi_components(range(n), edges), [[n - 3, n - 2, n - 1]])

    def test_documented_2020_adoption_in_frozen_snapshot(self):
        # Borough resolution CA20 28 207 records this date; never rewrite the raw file.
        rows, _, edges = parse((ROOT / 'data/catalogue.csv').read_bytes())
        source = '60d7f15cfd65315c035a6534'
        self.assertEqual(rows[source]['adoptionDate'], '0202-09-01')
        dates = [rows[t]['adoptionDate'] for t in {t for s, _, t in edges if s == source and t in rows}]
        self.assertTrue(all(dates))
        documented = '2020-09-01'
        self.assertEqual(Counter((d > documented) - (d < documented) for d in dates), {-1: 28, 0: 1})
