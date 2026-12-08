"""Catch broken relative documentation links and modules omitted from lake build."""
import re
import unittest
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]

class RepositoryTests(unittest.TestCase):
    def test_local_document_links_resolve(self):
        missing = []
        for doc in [*ROOT.glob('*.md'), *(ROOT/'notes').glob('*.md')]:
            for link in re.findall(r'\[[^\]\n]*\]\(([^\s)]+)\)', doc.read_text()):
                dest = urlsplit(link)
                if dest.scheme or not dest.path or dest.netloc:
                    continue
                p = doc.parent / unquote(dest.path)
                if not p.exists():
                    missing.append((doc.name, link))
        self.assertEqual(missing, [])

    def test_all_subject_modules_are_built(self):
        subjects = {'MontrealLaw.' + p.stem for p in (ROOT/'MontrealLaw').glob('*.lean')}
        imports = set(re.findall(r'^import (MontrealLaw\.[\w.]+)$',
                                 (ROOT/'MontrealLaw.lean').read_text(), re.MULTILINE))
        self.assertEqual(subjects, imports)
