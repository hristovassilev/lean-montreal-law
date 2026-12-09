"""Rebuild the five generated subject modules from the committed inventories.

These tests require only the Python standard library. They check the CSV-to-Lean
step. The separate pinned source-file commands in notes/ check text extraction.
"""
import csv
import importlib.util
import json
import unittest
from pathlib import Path

import articles
import bylaw_inventory
import charter
import traffic

ROOT = Path(__file__).resolve().parents[1]


def rows(path, columns, integers=()):
    """Keep row order. Treat an article number such as '45.1' as an identifier."""
    fields = columns.split()
    with (ROOT / path).open(encoding='utf-8', newline='') as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != fields:
            raise AssertionError(f'{path}: expected {fields}, got {reader.fieldnames}')
        return [tuple(int(r[k]) if k in integers and r[k] else r[k] for k in fields)
                for r in reader]


def report(path):
    return json.loads((ROOT / path).read_text(encoding='utf-8'))


class GeneratedSubjectTests(unittest.TestCase):
    def matches_file(self, path, generated):
        committed = (ROOT / path).read_bytes()
        rendered = generated.encode('utf-8')
        if committed != rendered:
            i = next((n for n, (a, b) in enumerate(zip(committed, rendered))
                      if a != b), min(len(committed), len(rendered)))
            self.fail(f'{path}: committed output differs at byte {i} '
                      f'(line {committed.count(bytes([10]), 0, i) + 1})')

    def test_housing_articles(self):
        heads = rows('data/articles.csv', 'article pdf_page heading_status', {'pdf_page'})
        edges = rows('data/articles-references.csv',
                     'source_article pdf_page target_article kind printed_number_or_range', {'pdf_page'})
        self.matches_file('MontrealLaw/Articles.lean', articles.lean_output(heads, edges))

    def test_water_inventory(self):
        prefix = 'results/bylaw-inventory-water-'
        heads = [(i, page, status == 'repealed') for i, page, status in
                 rows(prefix + 'articles.csv', 'article page status', {'page'})]
        edges = rows(prefix + 'references.csv', 'source page target', {'page'})
        named = [r[1:] for r in rows(prefix + 'repeals.csv', 'article_30_item instrument territory scope')]
        self.matches_file('MontrealLaw/BylawInventory.lean', bylaw_inventory.lean_file(heads, edges, named))

    def test_traffic_editions(self):
        prefix = 'results/traffic-'
        heads = rows(prefix + 'articles.csv', 'edition article pdf_page status', {'pdf_page'})
        edges = rows(prefix + 'references.csv', 'edition source pdf_page target kind', {'pdf_page'})
        external = rows(prefix + 'external.csv', 'edition source pdf_page target external_instrument', {'pdf_page'})
        numbered = rows(prefix + 'paragraphs.csv',
                        'edition source source_pdf_page target_article target_numbered_paragraph '
                        'target_pdf_page target_status',
                        {'source_pdf_page', 'target_numbered_paragraph', 'target_pdf_page'})
        alineas = rows(prefix + 'alineas.csv',
                       'edition source source_numbered_paragraph source_pdf_page target_article target_alinea '
                       'target_pdf_page target_opening target_ending',
                       {'source_numbered_paragraph', 'source_pdf_page', 'target_alinea', 'target_pdf_page'})
        tariffs = rows(prefix + 'tariffs.csv', 'edition article item pdf_page min_dollars max_dollars',
                       {'pdf_page', 'min_dollars', 'max_dollars'})
        data = {}
        for ed in traffic.PINS:
            headings = {i: (pg, s) for lang, i, pg, s in heads if lang == ed}
            data[ed] = (headings, *([r for r in group if r[0] == ed]
                                     for group in (edges, external, numbered, alineas, tariffs)))
        self.matches_file('MontrealLaw/Traffic.lean', traffic.make_lean(data))
        # JSON arrays represent both Python tuples and lists.
        counts = json.loads(json.dumps({ed: traffic.counts(*v) for ed, v in data.items()}))
        self.assertEqual(counts, report('results/traffic.json')['counts'])

    def test_charter_sections(self):
        inventory = rows('data/charter-sections.csv', 'language scope part designation marker')
        grouped = {lang: [r[1:] for r in inventory if r[0] == lang] for lang in ('fr', 'en')}
        self.matches_file('MontrealLaw/Charter.lean', charter.lean(grouped))

    def test_charter_links(self):
        spec = importlib.util.spec_from_file_location('charter_links', ROOT / 'tools/charter-links.py')
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        inventory = rows('data/charter-links.csv', 'language xhtml_part source_scope designation '
                         'occurrence_in_source target_chapter link_label epub_href', {'occurrence_in_source'})
        grouped = {lang: [r for r in inventory if r[0] == lang] for lang in ('fr', 'en')}
        hashes = {lang: edition['sha256'] for lang, edition in report('results/charter-sections.json')['editions'].items()}
        for path, text in module.generate_from_rows(grouped, hashes).items():
            self.matches_file(path, text)
