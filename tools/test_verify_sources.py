import hashlib
import json
import unittest

import verify_sources as src


class SourceChecks(unittest.TestCase):
    def test_matching_missing_and_changed(self):
        row = {'file': 'a', 'bytes': 2, 'sha256': hashlib.sha256(b'AB').hexdigest()}
        self.assertEqual(src.verify({'a': b'AB'}.__getitem__, [row]), [])
        self.assertEqual(src.verify({}.__getitem__, [row]), ['missing: a'])
        self.assertEqual(src.verify({'a': b'BA'}.__getitem__, [row]), ['different edition or bytes: a'])

    def test_primary_editions_are_the_ones_named_in_reports(self):
        import pathlib
        root = pathlib.Path(src.MANIFEST).parents[1]
        def report(name):
            return json.loads((root/'results'/name).read_text())
        rows = json.loads(src.MANIFEST.read_text())
        names = [r['file'] for r in rows]
        self.assertEqual(len(names), len(set(names)))
        pinned = {r['file']: r['sha256'] for r in rows if r['purpose'] == 'extractor'}
        traffic = report('traffic.json')['source_pins']
        charter = report('charter-sections.json')
        water = report('bylaw-inventory-water.json')
        self.assertEqual(pinned, {
            'housing-2026.pdf': report('articles.json')['pdf_sha256'], 'water-2017.pdf': water['sha256'],
            'traffic-2001.pdf': traffic['base_2001']['pdf_sha256'], 'traffic-mhm-2023.pdf': traffic['mhm_2023']['pdf_sha256'],
            'charter-fr.epub': charter['editions']['fr']['sha256'], 'charter-en.epub': charter['editions']['en']['sha256']})
